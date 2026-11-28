#!/usr/bin/env ruby
# frozen_string_literal: true

# Writes an all.T beside every nofib program, so that the GHC testsuite
# runs nofib: `hadrian/build test` has `nofib` among its root
# directories. Each test compiles the program with -O2, runs it in
# nofib's fast mode (that mode's arguments and standard input) and
# compares its output with nofib's expected output for the mode.
#
#   ruby nofib/make-tests.rb            # rewrite every all.T
#   ruby nofib/make-tests.rb --check    # exit 1 when an all.T is stale
#
# The programs are the SUBDIRS of each category Makefile (a program that
# is itself a SUBDIRS Makefile, hartel and eff, contributes its own
# subdirectories). A program's Makefile gives its arguments (FAST_OPTS,
# NORM_OPTS, PROG_ARGS), its compiler flags (SRC_HC_OPTS, Main_HC_OPTS)
# and its run-time options (SRC_RUNTEST_OPTS, EXTRA_RUNTEST_OPTS); the
# files beside it give the input and the expected output. Settings under
# a Makefile conditional (gc/happy's HEAP) are not read. See README.md,
# section "Testsuite".

require 'set'

NOFIB = __dir__
CATEGORIES = %w[imaginary spectral real shootout parallel smp gc].freeze
MODE = 'fast'

# Packages the compiler's global database does not have: a program that
# imports one of their modules is skipped, with the reason in its all.T.
ABSENT = {
  'random' => /^(> ?)?\s*import\s+(qualified\s+)?System\.Random\b/,
  'old-time' => /^(> ?)?\s*import\s+(qualified\s+)?System\.Time\b/,
  'unboxed-ref' => /^(> ?)?\s*import\s+(qualified\s+)?Data\.STRef\.Unboxed\b/
}.freeze

COMMON_UTILS = /^(> ?)?\s*import\s+(qualified\s+)?NofibUtils\b/
COMMON_PARALLEL = /^(> ?)?\s*import\s+(qualified\s+)?Control\.Parallel\b/
# A source may include a file of the parent directory (hartel's programs
# include Fast2haskell.hs with -I.. in their Makefiles).
INCLUDE = /^\s*#\s*include\s+"([^"]+)"/

JUNK = /\A(Makefile|all\.T|\.depend.*|.*\.(o|hi|p_o|p_hi|dyn_o|dyn_hi)|.*~|boot\.log|cachegrind\.out.*)\z/

def subdirs(makefile)
  text = File.read(makefile).gsub(/\\\n/, ' ')
  text.scan(/^SUBDIRS\s*\+?=\s*(.*)$/).flatten.join(' ').split
end

# Relative paths, category/program, of every program.
def programs
  list = []
  CATEGORIES.each do |cat|
    subdirs(File.join(NOFIB, cat, 'Makefile')).each do |prog|
      mk = File.join(NOFIB, cat, prog, 'Makefile')
      if File.read(mk).match?(/^SUBDIRS/)
        subdirs(mk).each { |sub| list << "#{cat}/#{prog}/#{sub}" }
      else
        list << "#{cat}/#{prog}"
      end
    end
  end
  list
end

# name -> [[op, value]] for the top-level assignments of a Makefile.
def parse_makefile(path)
  vars = Hash.new { |h, k| h[k] = [] }
  depth = 0
  File.read(path).gsub(/\\\n/, ' ').each_line do |line|
    line = line.sub(/#.*/, '').strip
    next if line.empty?

    if line.match?(/\Aif(eq|neq|def|ndef)\b/)
      depth += 1
    elsif line.match?(/\Aendif\b/)
      depth -= 1
    elsif depth.zero? && (m = line.match(/\A([A-Za-z_]\w*)\s*(\+=|:=|=)\s*(.*)\z/))
      vars[m[1]] << [m[2], m[3].strip]
    end
  end
  vars
end

# The value of a variable after its assignments, starting from initial.
def value(vars, name, initial = '')
  vars.fetch(name, []).reduce(initial) do |acc, (op, val)|
    op == '+=' ? [acc, val].reject(&:empty?).join(' ') : val
  end
end

def sources(dir)
  Dir.glob(File.join(dir, '**', '*.{hs,lhs}')).sort
end

def py_str(s)
  "'" + s.gsub('\\', '\\\\\\\\').gsub("'", "\\\\'") + "'"
end

def py_list(items)
  '[' + items.map { |i| py_str(i) }.join(', ') + ']'
end

# The test for one program, as the text of its all.T.
def test_text(rel)
  dir = File.join(NOFIB, rel)
  prog = File.basename(rel)
  depth = rel.count('/') + 1
  vars = parse_makefile(File.join(dir, 'Makefile'))
  files = Dir.children(dir).reject { |f| f.match?(JUNK) }.sort
  srcs = sources(dir)
  texts = srcs.to_h { |f| [f, File.binread(f).force_encoding('BINARY')] }
  problems = []

  fast_files = files.any? { |f| f.start_with?("#{prog}.fast") }
  # A boot.sh takes the mode itself and generates that mode's files.
  mode = vars.key?('FAST_OPTS') || fast_files || files.include?('boot.sh') ? 'fast' : 'norm'
  mode_opts = value(vars, "#{mode.upcase}_OPTS")
  args = value(vars, 'PROG_ARGS', mode_opts)
  runtest = [value(vars, 'SRC_RUNTEST_OPTS'), value(vars, 'EXTRA_RUNTEST_OPTS')].join(' ').split
  binary = runtest.delete('-stdout-binary')
  run_opts = [args, runtest.join(' ')].reject(&:empty?).join(' ').squeeze(' ')
  problems << "unexpanded make reference in #{run_opts}" if run_opts.include?('$(')

  hc_opts = ['-O2', '-w', '-rtsopts']
  extra = [value(vars, 'SRC_HC_OPTS'), value(vars, 'Main_HC_OPTS')].join(' ').split
  while (i = extra.index('-package'))
    extra.slice!(i, 2)
  end
  parent_includes = []
  if extra.delete('-I..')
    parent_includes = texts.values.flat_map { |t| t.scan(INCLUDE).flatten }.uniq
                           .select { |f| !files.include?(f) && File.exist?(File.join(dir, '..', f)) }
  end
  hc_opts += extra
  c_sources = vars.key?('SRCS') ? [] : files.grep(/\.c\z/)

  pick = lambda do |suffix|
    [prog + '.' + mode + suffix, prog + '.' + suffix].find { |f| files.include?(f) }
  end
  stdin = pick.call('stdin')
  stdout = pick.call('stdout')
  stderr = files.include?("#{prog}.stderr") ? "#{prog}.stderr" : nil

  main = if files.include?('Main.hs') || files.include?('Main.lhs')
           'Main'
         else
           excluded = value(vars, 'EXCLUDED_SRCS').split
           cands = srcs.select do |f|
             File.dirname(f) == dir && !excluded.include?(File.basename(f)) &&
               texts[f].match?(/^(> ?)?(module Main\b|main\s*(::|=))/)
           end
           problems << "main module candidates: #{cands.map { |f| File.basename(f) }.join(' ')}" if cands.size != 1
           cands.first ? File.basename(cands.first) : 'Main'
         end

  extra_files = files.map { |f| File.directory?(File.join(dir, f)) ? f + '/' : f }
  extra_files += parent_includes.map { |f| '../' + f }
  common = '../' * depth + 'nofib-common/'
  extra_files << common + 'NofibUtils.hs' if texts.values.any? { |t| t.match?(COMMON_UTILS) }
  extra_files << common + 'Control/' if texts.values.any? { |t| t.match?(COMMON_PARALLEL) }

  absent = ABSENT.select { |_, re| texts.values.any? { |t| t.match?(re) } }.keys

  lines = []
  lines << '# Generated by nofib/make-tests.rb from the Makefile and the files of'
  lines << '# this directory; rerun it rather than edit this file.'
  if files.include?('boot.sh')
    # The input or the expected output is generated by the program's
    # boot.sh (fasta's by a C reference implementation, banner's from a
    # template), and is too large to commit: the test runs the script,
    # compiles and runs the program, and compares the output itself.
    # The scripts of k-nucleotide and reverse-complement take fasta's C
    # reference implementation from the fasta directory, or from their
    # own; the test copies it beside them.
    extra_files << '../fasta/fasta-c.c' if File.read(File.join(dir, 'boot.sh')).include?('fasta-c.c') && prog != 'fasta'
    cmd = [
      "sh boot.sh . . \"$TEST_HC\" #{mode} > boot.log 2>&1 || exit 1",
      "\"$TEST_HC\" $TEST_HC_OPTS -v0 #{hc_opts.join(' ')} --make #{main} -o #{prog}_test || exit 1",
      "inp=#{prog}.#{mode}stdin; [ -f \"$inp\" ] || inp=#{prog}.stdin; [ -f \"$inp\" ] || inp=/dev/null",
      "exp=#{prog}.#{mode}stdout; [ -f \"$exp\" ] || exp=#{prog}.stdout",
      "./#{prog}_test #{run_opts} < \"$inp\" > #{prog}_test.out || exit 1",
      "cmp -s #{prog}_test.out \"$exp\" || { diff \"$exp\" #{prog}_test.out | head -20; exit 1; }"
    ].join('; ')
    lines << "test(#{py_str(test_name(rel))},"
    lines << "     [only_ways(['normal']), extra_files(#{py_list(extra_files)})],"
    lines << '     run_command,'
    lines << "     [#{py_str(cmd.gsub('{', '{{').gsub('}', '}}'))}])"
    return [lines.join("\n") + "\n", problems]
  end

  opts = ["only_ways(['normal'])", "extra_files(#{py_list(extra_files)})"]
  if binary && stdout.nil?
    opts << 'ignore_stdout'
    lines << '# nofib checks no output for this program (binary output, no'
    lines << '# expected file), and neither does the test.'
  else
    specs = []
    if stdout.nil?
      # Without a use_specs entry the driver expects the output to be
      # empty, which is what such programs print.
      lines << '# nofib has no expected output for this program (it prints'
      lines << '# nothing); the test expects no output.'
    else
      specs << "'stdout': #{py_str(stdout)}"
    end
    specs << "'stderr': #{py_str(stderr)}" if stderr
    opts << "use_specs({#{specs.join(', ')}})" unless specs.empty?
  end
  opts << "set_stdin(#{py_str(stdin)})" if stdin
  opts << "extra_run_opts(#{py_str(run_opts)})" unless run_opts.empty?
  unless absent.empty?
    lines << "# Skipped: the compiler's global database has no #{absent.join(', ')}."
    opts << 'skip'
  end
  lines << "test(#{py_str(test_name(rel))},"
  lines << '     [' + opts.join(",\n      ") + '],'
  lines << '     multimod_compile_and_run,'
  lines << "     [#{py_str(main)}, #{py_str((hc_opts + c_sources).join(' '))}])"
  [lines.join("\n") + "\n", problems]
end

def test_name(rel)
  'nofib_' + rel.tr('/', '_')
end

check = ARGV.include?('--check')
stale = []
problems = []
progs = programs
progs.each do |rel|
  text, probs = test_text(rel)
  probs.each { |p| problems << "#{rel}: #{p}" }
  path = File.join(NOFIB, rel, 'all.T')
  current = File.exist?(path) ? File.read(path) : nil
  next if current == text

  stale << rel
  File.write(path, text) unless check
end
puts "#{progs.size} programs; #{check ? 'stale' : 'written'}: #{stale.size}"
problems.each { |p| warn "make-tests.rb: #{p}" }
exit 1 if check && !stale.empty?
exit 1 unless problems.empty?
