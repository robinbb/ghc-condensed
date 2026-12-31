# frozen_string_literal: true

# Shared code of the tutorial's scripts (build, check, stubs): the site
# configuration, the pages with their pandoc ASTs, the examples that the
# pages define, and the results of the last check.

require 'digest'
require 'etc'
require 'json'
require 'open3'
require 'shellwords'
require 'yaml'

Encoding.default_external = Encoding::UTF_8
Encoding.default_internal = Encoding::UTF_8

module Tutorial
  ROOT = File.expand_path('..', __dir__)
  REPO = File.dirname(ROOT)
  PAGES = File.join(ROOT, 'pages')
  WORK = File.join(ROOT, '_work')
  SITE = File.join(ROOT, '_site')
  RESULTS = File.join(WORK, 'results.json')

  # The compilers that check every example: the attribute that states the
  # expected verdict, and the name that the pages use.
  COMPILERS = { 'ghc' => 'GHC', 'fork' => 'ghc-condensed' }.freeze

  # The judges of a variant, in the order that captions name them: the
  # compiler each runs and the attribute that states its expected verdict.
  # 'staged' is GHC run with the example's staging options, which make it
  # behave as nearly like the fork as GHC can.
  JUDGES = {
    'ghc' => { compiler: 'ghc', attr: 'ghc' },
    'staged' => { compiler: 'ghc', attr: 'ghc-staged' },
    'fork' => { compiler: 'fork', attr: 'fork' }
  }.freeze

  # The compilers that check uses when neither an option nor an environment
  # variable names one: the reference GHC beside the repository's checkout,
  # and this tree's ghc-condensed.
  DEFAULT_COMPILERS = {
    'ghc' => File.join(File.dirname(REPO), 'ghc-reference/_build/stage1/bin/ghc'),
    'fork' => File.join(REPO, '_build-lateccs/stage1/bin/ghc')
  }.freeze

  # The build tools of an example built with cabal (build=cabal), and the
  # two sets of them: the stock tools of the Nix shell, and the fork's (the
  # cabal-install that Hadrian builds beside the fork's ghc, and the corpus's
  # alex and happy, which ./tools builds with the fork).
  TOOLS = %w[cabal alex happy].freeze
  TOOL_SETS = %w[stock fork].freeze

  # The packages that ./tools builds, from the corpus, and the executables
  # that it takes from them.
  TOOL_SOURCES = {
    'alex' => 'external-packages/alex',
    'happy' => 'external-packages/vendored/happy',
    'happy-lib' => 'external-packages/vendored/happy-lib'
  }.freeze
  TOOL_EXES = %w[alex happy].freeze

  class Error < StandardError; end

  # The branch that this one ports against. The fork's compiler is always
  # built from the merge base with it, never from the branch's tip, which
  # moves without this branch.
  UPSTREAM = 'master'

  # The build root's record of the merge base from which ./compiler built it.
  STAMP = 'merge-base.json'

  module_function

  def git(*args)
    out, err, status = Open3.capture3('git', '-C', REPO, *args)
    raise Error, "git #{args.first}: #{err.strip}" unless status.success?

    out
  end

  def merge_base
    @merge_base ||= git('merge-base', 'HEAD', UPSTREAM).strip
  end

  def stamp_path(fork) = File.join(File.expand_path('../..', File.dirname(fork)), STAMP)

  def read_stamp(fork)
    path = stamp_path(fork)
    File.exist?(path) ? JSON.parse(File.read(path)) : nil
  end

  # A digest of what makes the compiler: its executable, the libraries of
  # the ghc package that it loads, and its global package database. A
  # rebuild that ./compiler did not make changes it.
  def compiler_digest(fork)
    lib = File.expand_path('../lib', File.dirname(fork))
    db = Open3.capture2(fork, '--print-global-package-db').first.strip
    files = [fork, *Dir.glob(File.join(lib, '*', 'libHSghc-[0-9]*.so')).sort, File.join(db, 'package.cache')]
    d = Digest::SHA256.new
    files.each { |f| d << File.basename(f) << "\0" << Digest::SHA256.file(f).hexdigest << "\0" }
    d.hexdigest
  end

  # Why the compiler is not one that ./compiler built from this branch's
  # merge base, or nil when it is.
  def compiler_fault(fork)
    stamp = read_stamp(fork)
    if stamp.nil?
      'nothing records the commit that it was built from'
    elsif stamp['merge_base'] != merge_base
      "it was built from #{stamp['merge_base'][0, 10]}"
    elsif stamp['digest'].nil?
      'its build did not finish'
    elsif stamp['digest'] != compiler_digest(fork)
      'it was rebuilt since by other means'
    end
  end

  def require_merge_base_compiler(fork)
    fault = compiler_fault(fork) or return
    raise Error, "#{fork} is not known to be built from this branch's merge base with " \
                 "#{UPSTREAM}, #{merge_base[0, 10]}: #{fault}. Run tutorial/compiler."
  end

  # The directory into which ./tools builds alex and happy for the fork:
  # _work/tools/DIGEST, the digest covering the fork's ghc, its global
  # package database, its cabal-install and the tools' sources, so that a
  # change to any of them asks for a new build.
  def fork_tools_dir(fork)
    bin = File.dirname(fork)
    db = Open3.capture2(fork, '--print-global-package-db').first.strip
    d = Digest::SHA256.new
    [fork, File.join(db, 'package.cache'), File.join(bin, 'cabal')].each do |f|
      d << f << "\0" << (File.exist?(f) ? Digest::SHA256.file(f).hexdigest : 'missing') << "\0"
    end
    TOOL_SOURCES.each_value do |dir|
      files = Open3.capture2('git', '-C', REPO, 'ls-files', '-z', '--', dir).first.split("\0").sort
      files.each do |f|
        path = File.join(REPO, f)
        d << f << "\0" << (File.file?(path) ? Digest::SHA256.file(path).hexdigest : 'missing') << "\0"
      end
    end
    File.join(WORK, 'tools', d.hexdigest[0, 12])
  end

  # Makes a Tutorial::Error end the script with a one-line message and no
  # backtrace: such an error is a fault in the pages, not in the script.
  def report_errors(script)
    at_exit do
      if $!.is_a?(Error)
        warn "#{script}: #{$!.message}"
        exit!(1)
      end
    end
  end

  def config
    @config ||= YAML.safe_load_file(File.join(ROOT, 'site.yaml'))
  end

  def pandoc(input, from:, to:, args: [])
    out, err, status = Open3.capture3('pandoc', '--from', from, '--to', to,
                                      *args, stdin_data: input)
    raise Error, "pandoc --from #{from} --to #{to}: #{err}" unless status.success?

    out
  end

  # Maps the block over the items on up to `jobs` threads, keeping the order.
  # An exception in a worker is raised again by the join.
  def parallel_map(items, jobs: Etc.nprocessors, &blk)
    queue = Queue.new
    items.each_with_index { |item, i| queue << [item, i] }
    results = Array.new(items.size)
    workers = Array.new([[jobs, items.size].min, 1].max) do
      Thread.new do
        Thread.current.report_on_exception = false # the join raises it
        while (job = (queue.pop(true) rescue nil))
          results[job[1]] = blk.call(job[0])
        end
      end
    end
    workers.each(&:join)
    results
  end

  # -- Pages ---------------------------------------------------------------

  Page = Struct.new(:path, :meta, :ast, :generated, keyword_init: true) do
    def title = meta.fetch('title')
    def summary = meta['summary']
    def stub? = meta['status'] == 'stub'
    def flag = meta['flag']
    def root = '../' * path.count('/')
    def html_path = "#{path.delete_suffix('.md')}.html"
  end

  FRONT_MATTER = /\A---\n(.*?)\n---\n/m

  def parse_page(path, text, generated: false)
    m = FRONT_MATTER.match(text) or raise Error, "#{path}: no front matter"
    meta = YAML.safe_load(m[1]) || {}
    raise Error, "#{path}: no title in the front matter" unless meta['title']

    Array(meta['codes']).each do |c|
      raise Error, "#{path}: #{c.inspect} is not a code GHC-nnnnn" unless c.to_s.match?(CODE)
    end
    # --preserve-tabs: a tab in an example must reach the compilers.
    ast = JSON.parse(pandoc(m.post_match, from: 'markdown', to: 'json', args: ['--preserve-tabs']))
    Page.new(path:, meta:, ast:, generated:)
  end

  def load_pages
    paths = Dir.glob('**/*.md', base: PAGES).sort
    parallel_map(paths) { |p| parse_page(p, File.read(File.join(PAGES, p))) }
  end

  # -- The pandoc AST ------------------------------------------------------

  BLOCKS = %w[Plain Para LineBlock CodeBlock RawBlock BlockQuote OrderedList
              BulletList DefinitionList Header HorizontalRule Table Figure
              Div].freeze

  def block?(node) = node.is_a?(Hash) && BLOCKS.include?(node['t'])

  # Yields every node that has a type, in document order (a parent before
  # its children).
  def each_node(node, &blk)
    case node
    when Array then node.each { |x| each_node(x, &blk) }
    when Hash
      blk.call(node) if node.key?('t')
      each_node(node['c'], &blk) if node.key?('c')
    end
  end

  def map_children(node)
    node.key?('c') ? node.merge('c' => yield(node['c'])) : node
  end

  # Rebuilds every list of blocks: the block is given each block, its
  # children already rebuilt, and returns a block or an array of blocks to
  # put in its place. Leaf blocks are given in document order.
  def map_blocks(node, &blk)
    case node
    when Array
      if !node.empty? && node.all? { |x| block?(x) }
        node.flat_map do |b|
          r = blk.call(map_children(b) { |c| map_blocks(c, &blk) })
          r.is_a?(Array) ? r : [r]
        end
      else
        node.map { |x| map_blocks(x, &blk) }
      end
    when Hash then map_children(node) { |c| map_blocks(c, &blk) }
    else node
    end
  end

  # Rebuilds every node that has a type, children first.
  def map_nodes(node, &blk)
    case node
    when Array then node.map { |x| map_nodes(x, &blk) }
    when Hash
      n = map_children(node) { |c| map_nodes(c, &blk) }
      n.key?('t') ? blk.call(n) : n
    else node
    end
  end

  def text(str)
    str.split(/( )/).reject(&:empty?).map do |w|
      w == ' ' ? { 't' => 'Space' } : { 't' => 'Str', 'c' => w }
    end
  end

  def code(str) = { 't' => 'Code', 'c' => [['', [], []], str] }
  def strong(inlines) = { 't' => 'Strong', 'c' => inlines }
  def link(inlines, url) = { 't' => 'Link', 'c' => [['', [], []], inlines, [url, '']] }
  def para(inlines) = { 't' => 'Para', 'c' => inlines }
  def raw_html(str) = { 't' => 'RawBlock', 'c' => ['html', str] }

  def code_block(str, classes = [])
    { 't' => 'CodeBlock', 'c' => [['', classes, []], str] }
  end

  def div(blocks, id: '', classes: [])
    { 't' => 'Div', 'c' => [[id, classes, []], blocks] }
  end

  # The plain text of inlines.
  def stringify(node)
    case node
    when Array then node.map { |x| stringify(x) }.join
    when Hash
      case node['t']
      when 'Str' then node['c']
      when 'Space', 'SoftBreak', 'LineBreak' then ' '
      when 'Code', 'Math', 'RawInline' then node['c'][1]
      when 'Link', 'Image', 'Span', 'Cite' then stringify(node['c'][1])
      when 'Quoted' then "\u201c#{stringify(node['c'][1])}\u201d"
      when 'Note' then ''
      else stringify(node['c'] || [])
      end
    else ''
    end
  end

  # -- Examples ------------------------------------------------------------

  # A diagnostic code: GHC's, or one that cabal-install reports itself.
  CODE = /\A(?:GHC-\d{5}|Cabal-\d{4})\z/
  CODE_IN_TEXT = /\[((?:GHC-\d{5})|(?:Cabal-\d{4}))\]/
  BEFORE = 'before'
  NAME = /\A[a-z0-9]+(?:-[a-z0-9]+)*\z/

  # An expected verdict: 'ok' or 'fail', and for a failure the diagnostic
  # codes that the compiler must report (it may report others as well).
  Expect = Struct.new(:outcome, :codes) do
    def to_s = codes.empty? ? outcome : "#{outcome}:#{codes.join(',')}"
  end

  def parse_expect(str, where)
    case str
    when 'ok' then Expect.new('ok', [])
    when 'fail' then Expect.new('fail', [])
    when /\Afail:((?:GHC-\d{5}|Cabal-\d{4})(?:,(?:GHC-\d{5}|Cabal-\d{4}))*)\z/
      Expect.new('fail', $1.split(','))
    else
      raise Error, "#{where}: an expectation is ok, fail or " \
                   "fail:CODE[,CODE...] (GHC-nnnnn or Cabal-nnnn), not #{str.inspect}"
    end
  end

  # How an example is built: 'ghc' (ghc --make over its .hs files) or
  # 'cabal' (cabal build over the package that its one .cabal file describes).
  BUILDS = %w[ghc cabal].freeze

  Example = Struct.new(:name, :page, :variants, :staging, :build, keyword_init: true)

  # One version of an example (conventionally 'before' or 'after'): its
  # files, each the concatenation of its blocks, the expected verdicts, and
  # its code blocks in document order, each with its position among the
  # page's example blocks. A 'before' variant is the program as GHC accepts
  # it, so both compilers judge it; every other variant is code written for
  # ghc-condensed, which alone judges it. Any variant may also be judged by
  # GHC with the example's staging options (`ghc-staged`).
  # An example built with cabal also names, per variant, the set of build
  # tools (TOOL_SETS) that builds it: by default the stock tools for a
  # `before` variant and the fork's for every other.
  Variant = Struct.new(:name, :files, :expect, :run, :options, :staging, :blocks,
                       :build, :tools, keyword_init: true) do
    def digest
      key = [files.to_a, options, staging, run]
      key += [build, tools] if build == 'cabal'
      Digest::SHA256.hexdigest(JSON.generate(key))
    end
    def cabal? = build == 'cabal'
    def anchor(example) = "example-#{example}-#{name}"
    def visible = blocks.reject { |b| b[:hidden] }
    def judges = JUDGES.keys & expect.keys
    # The options with which a judge compiles the variant.
    def options_for(judge) = judge == 'staged' ? options + staging : options
    def original? = name == BEFORE
  end

  def default_file(text)
    m = /^module\s+([A-Z][\w.']*)/.match(text)
    m ? "#{m[1].tr('.', '/')}.hs" : 'Main.hs'
  end

  # The examples of all pages, by name. Raises on any inconsistency, so that
  # check and build agree on what the pages say.
  def collect_examples(pages)
    examples = {}
    pages.each do |page|
      seq = 0
      each_node(page.ast['blocks']) do |node|
        next unless node['t'] == 'CodeBlock'

        (_, classes, kvs), text = node['c']
        attrs = kvs.to_h
        next unless attrs.key?('example')

        add_block(examples, page, attrs, classes, text, node, seq)
        seq += 1
      end
    end
    examples.each_value do |ex|
      ex.variants.each_value do |v|
        v.options ||= []
        where = "#{ex.page}: example #{ex.name}, variant #{v.name}"
        raise Error, "#{where}: no expected verdict for ghc-condensed (fork=)" unless v.expect['fork']
        if v.original?
          raise Error, "#{where}: a before variant needs ghc=ok" unless v.expect['ghc']&.outcome == 'ok'
        elsif v.expect.key?('ghc')
          raise Error, "#{where}: only a before variant has a GHC verdict (ghc=)"
        end
        v.staging = ex.staging || []
        v.build = ex.build || 'ghc'
        if v.cabal?
          v.tools ||= v.original? ? 'stock' : 'fork'
          n = v.files.keys.count { |f| f.end_with?('.cabal') && !f.include?('/') }
          raise Error, "#{where}: build=cabal needs exactly one .cabal file at the top, not #{n}" unless n == 1
        elsif v.tools
          raise Error, "#{where}: tools= is for an example built with cabal (build=cabal)"
        end
        raise Error, "#{where}: ghc-staged needs the example's staging-options" if
          v.expect['staged'] && ex.staging.nil?
      end
      if ex.staging && ex.variants.values.none? { |v| v.expect['staged'] }
        raise Error, "#{ex.page}: example #{ex.name}: staging-options, but no variant has ghc-staged"
      end
    end
    examples
  end

  def add_block(examples, page, attrs, classes, text, node, seq)
    name = attrs['example']
    vname = attrs.fetch('variant', 'main')
    where = "#{page.path}: example #{name}, variant #{vname}"
    [name, vname].each do |n|
      raise Error, "#{where}: #{n.inspect} is not lower-case words joined by hyphens" unless NAME.match?(n)
    end
    ex = (examples[name] ||= Example.new(name:, page: page.path, variants: {}))
    raise Error, "#{where}: the example is already defined in #{ex.page}" unless ex.page == page.path

    v = (ex.variants[vname] ||= Variant.new(name: vname, files: {}, expect: {},
                                            run: false, options: nil, staging: nil, blocks: []))
    if attrs.key?('build')
      b = attrs['build']
      raise Error, "#{where}: build= is #{BUILDS.join(' or ')}, not #{b.inspect}" unless BUILDS.include?(b)
      raise Error, "#{where}: two different build= in one example" if ex.build && ex.build != b

      ex.build = b
    end
    if attrs.key?('tools')
      t = attrs['tools']
      raise Error, "#{where}: tools= is #{TOOL_SETS.join(' or ')}, not #{t.inspect}" unless TOOL_SETS.include?(t)
      raise Error, "#{where}: two different tools= in one variant" if v.tools && v.tools != t

      v.tools = t
    end
    file = attrs['file'] || default_file(text)
    raise Error, "#{where}: #{file.inspect} is not a relative path inside the example" if
      file.start_with?('/') || file.split('/').include?('..')

    v.files[file] = v.files.key?(file) ? "#{v.files[file]}\n#{text}\n" : "#{text}\n"
    JUDGES.each do |j, spec|
      next unless attrs.key?(spec[:attr])

      e = parse_expect(attrs[spec[:attr]], where)
      raise Error, "#{where}: two different expected verdicts for #{spec[:attr]}" if v.expect[j] && v.expect[j] != e

      v.expect[j] = e
    end
    if attrs.key?('staging-options')
      opts = Shellwords.split(attrs['staging-options'])
      raise Error, "#{where}: two different staging-options in one example" if ex.staging && ex.staging != opts

      ex.staging = opts
    end
    if attrs.key?('run')
      how = attrs['run']
      raise Error, "#{where}: run= is yes or runghc, not #{how.inspect}" unless %w[yes runghc].include?(how)
      raise Error, "#{where}: run=runghc in a package built with cabal" if how == 'runghc' && ex.build == 'cabal'

      v.run = how == 'yes' ? true : how
    end
    if attrs.key?('ghc-options')
      opts = Shellwords.split(attrs['ghc-options'])
      raise Error, "#{where}: two different ghc-options" if v.options && v.options != opts

      v.options = opts
    end
    v.blocks << { seq:, block: node, hidden: classes.include?('hidden'), file: }
  end

  # -- Staging ------------------------------------------------------------

  # Every GHC option that a flag page names under `staging`, the extensions
  # first: together they make GHC behave as nearly as it can like the fork.
  def staging_set(pages)
    opts = pages.select(&:flag).flat_map { |pg| Array(pg.meta['staging']) }.uniq
    opts.sort_by { |o| [o.start_with?('-X') ? 0 : 1, o.downcase] }
  end

  # The module that check compiles with GHC under the whole staging set, to
  # show that GHC accepts the options together.
  STAGING_PROBE = <<~HS
    module Main (main) where

    import Prelude (IO, pure)

    main :: IO ()
    main = pure ()
  HS

  # -- Results -------------------------------------------------------------

  # The results of the last check. The fork's verdicts are left out, and so
  # count as unchecked, when its compiler was built from another commit than
  # the present merge base: a rebase makes them stale.
  def load_results
    return { 'examples' => {} } unless File.exist?(RESULTS)

    results = JSON.parse(File.read(RESULTS))
    unless results.dig('compilers', 'fork', 'merge_base') == merge_base
      results['compilers']&.delete('fork')
      results['examples'].each_value { |ex| ex['variants'].each_value { |v| v.delete('fork') } }
    end
    results
  end

  # The variant's recorded result, or nil when none was recorded for its
  # current text.
  def result(results, example, variant)
    r = results.dig('examples', example.name, 'variants', variant.name)
    r if r && r['digest'] == variant.digest
  end

  # The name of a judge, as the pages and the check's report give it.
  def judge_name(variant, judge)
    judge == 'staged' ? "GHC with #{variant.staging.join(' ')}" : COMPILERS[JUDGES[judge][:compiler]]
  end

  # :pass, :mismatch or :unchecked, for one judge.
  def status(results, example, variant, compiler)
    case result(results, example, variant)&.dig(compiler, 'verdict')
    when 'pass' then :pass
    when 'mismatch' then :mismatch
    else :unchecked
    end
  end
end
