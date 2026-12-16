#!/usr/bin/env ruby
# frozen_string_literal: true
# Give the local bindings MonoLocalBinds stops generalising a signature.
# The component's errors under -XMonoLocalBinds (the scan's typecheck.rb
# output, kept as <odir>/errors.txt) name the local binding and its
# position in their "Relevant bindings"; a typecheck with
# -Wmissing-local-signatures and no MonoLocalBinds prints the binding's
# inferred polymorphic type at that position (kept as <odir>/sigs.txt);
# the signature goes on a line of its own before the binding, at its
# column, the `forall` of inferred variables dropped. Left for a hand
# edit, and logged: a type mentioning a variable the binding does not
# bind (an outer scoped variable), a qualified name, a nested forall, a
# binding with no inferred type (it has a signature, or is a pattern
# binding), a name not at the reported position.
#   mlb-fix.rb DIST PROJECT|- PKG[:COMP] [--dry] [--no-typecheck] [--log FILE]
#   mlb-fix.rb --tree ERRORS.log SIGS.log [--dry] [--log FILE]   (in-tree packages: Hadrian logs, repo-relative paths)
require 'json'
require 'fileutils'
require 'open3'
require 'set'
ROOT = '/home/anon/repos/robinbb/ghc-condensed'
Dir.chdir(ROOT)
dry = ARGV.delete('--dry')
no_tc = ARGV.delete('--no-typecheck')
log_path = (i = ARGV.index('--log')) ? ARGV.slice!(i, 2)[1] : nil
if ARGV.delete('--tree')
  src_opt = (i = ARGV.index('--src')) ? ARGV.slice!(i, 2)[1] : nil
  errors_file, sigs_file = ARGV
  abort 'mlb-fix.rb --tree ERRORS.log SIGS.log [--src DIR] [--dry] [--log FILE]' unless errors_file && sigs_file
  project, spec, src = 'tree', File.basename(errors_file), (src_opt ? File.expand_path(src_opt) : ROOT)
else
  dist, project, spec = ARGV
  abort 'mlb-fix.rb DIST PROJECT|- PKG[:COMP] [--dry] [--no-typecheck] [--log FILE]' unless dist && project && spec
  dist = File.expand_path(dist)
  odir = File.join(ROOT, '_build-work', 'typecheck', "#{project}-#{spec.tr(':', '-')}")
  errors_file = File.join(odir, 'errors.txt')
  sigs_file = File.join(odir, 'sigs.txt')
  unless File.exist?(errors_file)
    abort "#{odir}: no output.txt (run the scan first)" unless File.exist?(File.join(odir, 'output.txt'))
    FileUtils.cp(File.join(odir, 'output.txt'), errors_file)
  end
  unless no_tc && File.exist?(sigs_file)
    # the inferred types with MonoLocalBinds off, whatever the package's language
    o, = Open3.capture2e('ruby', 'external-packages/typecheck.rb', dist, project, spec, '-XNoMonoLocalBinds', '-Wmissing-local-signatures')
    File.write(sigs_file, File.read(File.join(odir, 'output.txt')))
    File.write(File.join(odir, 'sigs-summary.txt'), o)
  end
  # the package's source directory, from the plan
  plan_root = project == '-' ? dist : File.join(dist, 'projects', project)
  plan = JSON.parse(File.read(File.join(plan_root, 'cache', 'plan.json')))
  pkg = spec.split(':').first
  unit = plan['install-plan'].find { |u| u['pkg-name'] == pkg && u['style'] == 'local' } or abort "#{pkg}: not in the plan"
  src = unit['pkg-src']['path']
  src = File.join(ROOT, src) unless src.start_with?('/')
end

def blocks(text, head)
  out = []
  cur = nil
  text.each_line do |l|
    if (m = l.match(head))
      out << cur if cur
      cur = [m, +l]
    elsif cur && l =~ /\A\S/ && l !~ /\A\s*\z/
      out << cur
      cur = nil
    elsif cur
      cur[1] << l
    end
  end
  out << cur if cur
  out
end

SIG = /\A(\S+?):(\d+):(\d+): warning: \[GHC-64414\]/
sigs = {}
blocks(File.read(sigs_file, encoding: 'UTF-8', invalid: :replace), SIG).each do |m, body|
  ls = body.lines
  i = ls.index { |l| l =~ /Polymorphic local binding with no type signature:/ } or next
  first = ls[i + 1] or next
  fm = first.chomp.match(/\A(\s+)(\S+) :: (.*)\z/) or next
  indent = fm[1].size
  type = [fm[3].strip]
  j = i + 2
  while j < ls.size && ls[j] =~ /\A\s+\S/ && ls[j][/\A\s*/].size > indent && ls[j] !~ /\A\s+•/
    type << ls[j].strip
    j += 1
  end
  sigs[[m[1], m[2].to_i, m[3].to_i]] = [fm[2], type.join(' ')]
end

BASE_ERRS = File.read(sigs_file, encoding: 'UTF-8', invalid: :replace).scan(/^(\S+?:(?:\d+:\d+|\(\d+,\d+\)-\(\d+,\d+\))): error: \[GHC-\d+\]/).flatten.to_set
ERR = /\A(\S+?):(?:(\d+):(\d+)(?:-\d+)?|\((\d+),(\d+)\)-\(\d+,\d+\)): error: \[GHC-(\d+)\]/
candidates = {} # [path, line, col] => [name, reasons]
blocks(File.read(errors_file, encoding: 'UTF-8', invalid: :replace), ERR).each do |m, body|
  next if BASE_ERRS.include?(m[0][/\A(\S+?:(?:\d+:\d+|\(\d+,\d+\)-\(\d+,\d+\)))/, 1])
  hint_lines = body.lines.select { |l| l =~ /\b(In the|namely|In an equation for|In a stmt|In the expression|In a case alternative|In a pattern)/ }
  # every identifier of the message: the expression it quotes runs over several lines
  hints = (hint_lines.flat_map { |l| l.scan(/‘([^’]+)’/).flatten } + body.scan(/(?<![\w'.])[a-z_][\w']*/)).uniq
  # the local bindings the message lists as relevant, named in it
  rel = body.split('Relevant bindings include', 2)[1]
  chosen = []
  if rel
    locals = rel.scan(/^\s+(\S+) :: ((?:.|\n)*?)\s*\(bound at ([^\s:]+):(\d+):(\d+)\)/).map { |n, _t, p, l, c| [n, p, l.to_i, c.to_i] }
    locals.reject! { |_n, _p, _l, c| c == 1 }
    chosen = locals.select { |n, _p, _l, _c| hints.include?(n) }
    chosen = locals if chosen.empty?
  end
  # and the inferred-type report's locals inside the enclosing top-level
  # binding whose name the message mentions (a culprit used from another
  # local is listed nowhere else)
  epath = m[1]
  eline = (m[2] || m[4]).to_i
  file = (epath.start_with?('/') ? epath : File.join(src, epath))
  if File.exist?(file)
    ls = File.readlines(file)
    top = (0...(eline - 1)).to_a.reverse.find { |k| (ls[k] =~ /\A[a-z_][\w']*\b/ && ls[k] !~ /\A[a-z_][\w']*\s*::/ && ls[k] !~ /\A(import|module|data|type|newtype|where|infix)/) || ls[k] =~ /\A(instance|class)\b/ }
    bot = top ? (((top + 1)...ls.size).find { |k| ls[k] =~ /\A\S/ && ls[k] !~ /\A\s*\z/ } || ls.size) : nil
    if top
      chosen += sigs.select { |(sp, sl, _sc), (sn, _st)| sp == epath && sl > top && sl <= bot && hints.include?(sn) }
                    .map { |(sp, sl, sc), (sn, _st)| [sn, sp, sl, sc] }
    end
  end
  chosen.uniq!
  next if chosen.empty?
  outer = body.scan(/In an equation for ‘([^’]+)’/).flatten.last
  chosen.each do |n, p, l, c|
    key = [p, l, c]
    candidates[key] ||= [n, [], outer]
    candidates[key][1] << m[6]
  end
end


def normalise(type)
  type = type.gsub(/(?<![\w'.])[a-z][\w.-]*:(?=[A-Z])/, '')
  binders = []
  # the binders: bare variables, `(v :: k)` or inferred `{v :: k}`, whose kinds may hold dots
  if (m = type.match(/\Aforall((?:\s+(?:\{[^}]*\}|\([^)]*\)|[a-z_][\w']*))+)\s*\.\s*/))
    m[1].scan(/\{([^}]*)\}|\(([^)]*)\)|(\S+)/).each do |a, b, c|
      v = (a || b || c).to_s.strip.split(/\s*::/).first.to_s.strip
      binders << v unless v.empty?
    end
    type = type[m[0].size..]
  end
  [type, binders]
end

def wrap_sig(prefix, name, type, width = 76)
  head = "#{prefix}#{name} :: "
  return [head + type] if (head + type).size <= width
  parts = []
  depth = 0
  cur = +''
  i = 0
  while i < type.size
    ch = type[i]
    depth += 1 if '([{'.include?(ch)
    depth -= 1 if ')]}'.include?(ch)
    if depth.zero? && type[i, 4] == ' -> '
      parts << cur + ' ->'
      cur = +''
      i += 4
      next
    end
    cur << ch
    i += 1
  end
  parts << cur
  cont = ' ' * head.size
  lines = [head + parts.shift]
  parts.each do |p|
    if (lines[-1] + ' ' + p).size <= width then lines[-1] = lines[-1] + ' ' + p
    else lines << cont + p
    end
  end
  lines
end

# names GHC prints with their defining module when they are not in scope, and
# the public module to import them from
PUBLIC = {
  'GHC.Internal.Control.Monad.IO.Class.MonadIO' => 'Control.Monad.IO.Class', 'GHC.Internal.IO.FilePath' => 'System.IO',
  'GHC.Internal.Types.Char' => 'Data.Char', 'GHC.Internal.Types.Bool' => 'Data.Bool',
  'GHC.Internal.Types.Int' => 'Data.Int', 'GHC.Internal.Types.Word' => 'Data.Word',
  'GHC.Internal.Types.Double' => 'Prelude', 'GHC.Internal.Types.Float' => 'Prelude',
  'GHC.Internal.Types.Ordering' => 'Data.Ord', 'GHC.Internal.Types.IO' => 'System.IO',
  'GHC.Internal.Base.String' => 'Data.String', 'GHC.Internal.Maybe.Maybe' => 'Data.Maybe',
  'GHC.Internal.Data.Either.Either' => 'Data.Either', 'GHC.Internal.Data.Data.Data' => 'Data.Data',
  'GHC.Internal.Read.Read' => 'Text.Read', 'GHC.Internal.Show.Show' => 'Text.Show',
  'GHC.Internal.Classes.Eq' => 'Data.Eq', 'GHC.Internal.Classes.Ord' => 'Data.Ord',
  'GHC.Internal.Num.Num' => 'Prelude', 'GHC.Internal.Real.Integral' => 'Prelude',
  'GHC.Internal.Base.Monad' => 'Control.Monad', 'GHC.Internal.Base.Functor' => 'Data.Functor',
  'GHC.Internal.Base.Applicative' => 'Control.Applicative', 'GHC.Internal.Base.Monoid' => 'Data.Monoid',
  'GHC.Internal.Base.Semigroup' => 'Data.Semigroup', 'GHC.Internal.ST.ST' => 'Control.Monad.ST',
  'GHC.Internal.Bignum.Integer.Integer' => 'Prelude', 'GHC.Internal.Bignum.Natural.Natural' => 'Numeric.Natural',
  'Data.ByteString.Internal.Type.ByteString' => 'Data.ByteString',
  'Data.ByteString.Internal.Type.StrictByteString' => 'Data.ByteString',
  'Data.ByteString.Lazy.Internal.LazyByteString' => 'Data.ByteString.Lazy',
  'Data.ByteString.Lazy.Internal.ByteString' => 'Data.ByteString.Lazy',
  'Data.Text.Internal.Text' => 'Data.Text', 'Data.Text.Internal.Lazy.Text' => 'Data.Text.Lazy',
}.freeze
imports_needed = {}
stats = Hash.new(0)
edits = Hash.new { |h, k| h[k] = [] } # path => [[line, col, name, type]]
foralls = Hash.new { |h, k| h[k] = Hash.new { |g, j| g[j] = [] } } # path => outer name => free vars
log = []
candidates.each do |(path, line, col), (name, codes, outer)|
  entry = sigs[[path, line, col]]
  status = nil
  type = nil
  if entry.nil?
    status = 'no inferred type'
  elsif entry[0] != name
    status = "name mismatch (#{entry[0]})"
  else
    type, binders = normalise(entry[1])
    vars = type.gsub(/\b[A-Z][\w']*(\.[A-Z][\w']*)*\.[\w']+/, '').scan(/(?<![\w'.])[a-z_][\w']*/).uniq
    free = vars - binders
    # a generalised variable with the name of one the outer signature scopes
    # would be captured once that signature has its forall: rename it
    if outer && (file = (path.start_with?('/') ? path : File.join(src, path))) && File.exist?(file)
      ls0 = File.readlines(file)
      i0 = ls0.index { |l| l =~ /\A#{Regexp.escape(outer)}\s*::/ } || ls0.index { |l| l =~ /\A#{Regexp.escape(outer)}\s*\z/ }
      if i0
        e0 = ((i0 + 1)...ls0.size).find { |k| ls0[k] =~ /\A\S/ } || ls0.size
        outer_vars = ls0[i0...e0].join.sub(/\A\S+\s*::/, '').gsub(/\b[A-Z][\w']*(\.[A-Z][\w']*)*\.[\w']+/, '').scan(/(?<![\w'.])[a-z_][\w']*/).uniq - %w[forall]
        (binders & outer_vars).each do |v|
          type = type.gsub(/(?<![\w'.])#{Regexp.escape(v)}(?![\w'])/, "#{v}_l")
          binders[binders.index(v)] = "#{v}_l"
        end
      end
    end
    if type.include?('forall') then status = 'nested forall'
    elsif (quals = type.scan(/(?<![\w'.])((?:[A-Z][\w']*\.)+)[A-Za-z]/).flatten.map { |q| q.chomp('.') }.uniq).any? &&
          (file = (path.start_with?('/') ? path : File.join(src, path))) && (ftext = File.exist?(file) ? File.read(file) : '') &&
          (known = ftext.scan(/^import\s+(?:qualified\s+)?(?:"[^"]*"\s+)?([\w.]+)(?:\s+as\s+([\w.]+))?/).flatten.compact.uniq) &&
          (bad = quals - known).any?
      # a name printed with its defining module is one not in scope by its
      # own name; when the file uses that bare name anyway (so it is in
      # scope through some import), the qualifier goes
      bad.each do |q|
        type = type.gsub(/(?<![\w'.])#{Regexp.escape(q)}\.([A-Z][\w']*)/) do
          n = $1
          if ftext =~ /(?<![\w'.])#{Regexp.escape(n)}(?![\w'])/ then n
          elsif (mod = PUBLIC["#{q}.#{n}"]) then (imports_needed[path] ||= []) << [mod, n]; n
          else "#{q}.#{n}"
          end
        end
      end
      left = type.scan(/(?<![\w'.])((?:[A-Z][\w']*\.)+)[A-Za-z]/).flatten.map { |q| q.chomp('.') }.uniq - known
      status = "qualified name #{left.join(' ')}" if left.any?
    elsif !free.empty?
      # an outer scoped variable: the enclosing top-level signature gets a
      # forall for it (ExplicitForAll and ScopedTypeVariables are always on);
      # the enclosing binding is the last column-0 definition above the site
      file = (path.start_with?('/') ? path : File.join(src, path))
      if File.exist?(file)
        above = File.readlines(file).first(line - 1).reverse.find { |l| (l =~ /\A[a-z_][\w']*\b/ && l !~ /\A[a-z_][\w']*\s*::/ && l !~ /\A(import|module|data|type|newtype|where|infix)/) || l =~ /\A(instance|class)\b/ }
        outer = above[/\A[a-z_][\w']*/] if above && above !~ /\A(instance|class)\b/
      end
      if outer
        foralls[path][outer] |= free
        status = "signature, forall #{free.join(' ')} on #{outer}"
      else
        status = "outer type variable #{free.join(' ')}"
      end
    end
  end
  if status.nil?
    edits[path] << [line, col, name, type]
    status = 'signature'
  elsif status.start_with?('signature, forall')
    edits[path] << [line, col, name, type]
  end
  stats[status.split(' ').first(2).join(' ')] += 1
  log << [project, spec, path, line, col, name, status, codes.uniq.join(','), type].join("\t")
end

written = 0
edits.each do |path, es|
  file = (path.start_with?('/') ? path : File.join(src, path))
  (log << "#{project}\t#{spec}\t#{path}\t\t\t\tmissing file"; next) unless File.exist?(file)
  lines = File.readlines(file)
  seen_lines = {}
  es.sort_by { |l, c, _n, _t| [-l, -c] }.each do |l, c, name, type|
    text = lines[l - 1]
    (log << "#{project}\t#{spec}\t#{path}\t#{l}\t#{c}\t#{name}\tline edited twice"; next) if seen_lines[l]
    prefix = text[0...(c - 1)]
    rest = text[(c - 1)..]
    if rest =~ /\A#{Regexp.escape(name)}\s*::/ || (l > 1 && lines[l - 2] =~ /\A\s*#{Regexp.escape(name)}\s*::/)
      log << "#{project}\t#{spec}\t#{path}\t#{l}\t#{c}\t#{name}\tsignature present"
      stats['signature'] -= 1
      stats['present'] += 1
      next
    end
    unless rest =~ /\A#{Regexp.escape(name)}(?![\w'])/ && (prefix =~ /\A\s*\z/ || prefix =~ /(\bwhere|\blet|\{|;)\s*\z/)
      log << "#{project}\t#{spec}\t#{path}\t#{l}\t#{c}\t#{name}\tname not at position"
      stats['signature'] -= 1
      stats['name not'] += 1
      next
    end
    sig_lines = wrap_sig(prefix, name, type).map { |x| x + "\n" }
    lines[l - 1, 1] = sig_lines + [' ' * prefix.size + rest]
    seen_lines[l] = true
    written += 1
  end
  # the outer signatures' foralls (same-line replacements, so after the insertions)
  foralls[path].each do |outer, vars|
    i = lines.index { |l| l =~ /\A#{Regexp.escape(outer)}\s*::/ }
    if i.nil? && (j = lines.index { |l| l =~ /\A#{Regexp.escape(outer)}\s*\z/ }) && lines[j + 1] =~ /\A\s+::/
      # `name` on one line, `:: type` on the next: join them for the edit
      lines[j, 2] = [lines[j].chomp + ' ' + lines[j + 1].lstrip]
      i = j
    end
    sig_end = i ? ((i + 1)...lines.size).find { |k| lines[k] =~ /\A\S/ } || lines.size : nil
    sig_text = i ? lines[i...sig_end].join : ''
    if i.nil?
      log << "#{project}\t#{spec}\t#{path}\t\t\t#{outer}\tno top-level signature for the forall #{vars.join(' ')}"
      stats['no outer'] += 1
    elsif sig_text =~ /\A\S+\s*::\s*forall\b/
      bound = sig_text[/\A\S+\s*::\s*forall\b([^.]*)\./, 1].to_s.scan(/(?<![\w'.])[a-z_][\w']*/)
      missing = vars - bound
      if missing.empty?
        log << "#{project}\t#{spec}\t#{path}\t#{i + 1}\t\t#{outer}\tforall binds #{vars.join(' ')} already"
        stats['forall present'] += 1
      else
        lines[i] = lines[i].sub(/\A(\S+\s*::\s*forall\b)([^.]*)\./) { "#{$1}#{$2} #{missing.join(' ')}." }
        stats['outer forall extended'] += 1
      end
    elsif (missing = vars.reject { |v| sig_text =~ /(?<![\w'.])#{Regexp.escape(v)}(?![\w'])/ }).any?
      log << "#{project}\t#{spec}\t#{path}\t#{i + 1}\t\t#{outer}\tvariable #{missing.join(' ')} not in the signature"
      stats['var not in outer'] += 1
    else
      # the signature's own variables: those of nested foralls (rank-n arguments) are not the outer binding's
      nested = sig_text.scan(/\bforall\b([^.]*)\./).flatten.flat_map { |b| b.scan(/(?<![\w'.])[a-z_][\w']*/) }
      all_vars = sig_text.gsub(/--.*$/, '').sub(/\A\S+\s*::/, '').gsub(/\bforall\b[^.]*\./, '').gsub(/\b[A-Z][\w']*(\.[A-Z][\w']*)*\.[\w']+/, '').scan(/(?<![\w'.])[a-z_][\w']*/).uniq - nested
      lines[i] = lines[i].sub(/\A(#{Regexp.escape(outer)}\s*::\s*)/) { "#{$1}forall #{all_vars.join(' ')}. " }
      stats['outer forall'] += 1
    end
  end
  (imports_needed[path] || []).group_by(&:first).each do |mod, pairs|
    names = pairs.map(&:last).uniq
    # after the file's first import: the last one may sit in a CPP branch,
    # and a late #endif is no import block
    k = lines.index { |l| l =~ /\Aimport\b/ } || lines.index { |l| l =~ /\Amodule\b/ } || 0
    lines.insert(k + 1, "import #{mod} (#{names.join(', ')})\n")
    stats['import added'] += 1
  end
  File.write(file, lines.join) unless dry
end
File.open(log_path, 'a') { |f| log.each { |x| f.puts x } } if log_path
puts "#{project} #{spec}: #{candidates.size} local bindings, #{written} signatures#{dry ? ' (dry)' : ''}; #{stats.map { |k, v| "#{k}: #{v}" }.join(', ')}"
