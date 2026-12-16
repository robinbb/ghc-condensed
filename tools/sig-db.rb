#!/usr/bin/env ruby
# frozen_string_literal: true
# The do-bind sites whose discarded type was a type variable only because
# the enclosing function has no signature: the parameter whose result the
# statement discards is an `IO ()` action (or `[String] -> IO ()`) at every
# call, so the function gets the signature and the statement goes back to
# a body statement. shake's test drivers (`test build = ..`, passed to
# testBuild/testBuildArgs, whose argument type is `([String] -> IO ()) ->
# IO ()`), conc066's `loop restore`, hTell001's three recordDoAndRepos
# functions and rebindable2's `test_do` (whose `f;` statement is the
# test's use of `>>`). Also the two helpers whose `[()]` result was built
# with `sequence`: num005's `present` and cmp64's testInts/testWords use
# `sequence_`, and their callers' statements go back. Reverting a site
# removes its `_ <- ` and moves the continuation lines (indented past the
# statement's column) back by five.
#   sig-db.rb INVENTORY.tsv [--dry]
ROOT = '/home/anon/repos/robinbb/ghc-condensed'
Dir.chdir(ROOT)
dry = ARGV.delete('--dry')
inv = File.readlines(ARGV[0] || abort('sig-db.rb INVENTORY.tsv [--dry]')).map { |l| l.chomp.split("\t", 9) }

def indent_width(line)
  v = 0
  line.each_char do |c|
    case c
    when ' ' then v += 1
    when "\t" then v = (v / 8 + 1) * 8
    else break
    end
  end
  v
end

# remove `_ <- ` at (ln, col) and shift the continuation lines back
def revert_site(lines, ln, col)
  line = lines[ln - 1]
  raise "#{ln}:#{col}: not a site: #{line}" unless line[col, 5] == '_ <- '
  lines[ln - 1] = line[0, col] + line[(col + 5)..]
  j = ln
  while j < lines.size
    l = lines[j]
    s = l.lstrip
    if s.empty? || s.start_with?('--') || s.start_with?('#')
      j += 1
      next
    end
    w = indent_width(l)
    break unless w > col
    lines[j] = (' ' * (w - 5)) + s
    j += 1
  end
end

def add_item(lines, re, name)
  k = lines.index { |l| l =~ re } or return false
  lines[k] = lines[k].sub(/\(\s*/) { "(#{name}, " }.sub(/\(#{Regexp.escape(name)}, \)/, "(#{name})")
  true
end

LOG = []
def edit(path, dry)
  lines = File.binread(path).force_encoding('UTF-8').split(/(?<=\n)/)
  before = lines.dup
  yield lines
  return if lines == before
  LOG << path
  File.binwrite(path, lines.join) unless dry
end

sites_of = ->(path, head) { inv.select { |r| r[0] == path && r[4] == head }.map { |r| [r[1].to_i, r[2].to_i] }.sort.reverse }

# shake's test drivers
Dir.glob('external-packages/shake/src/Test/*.hs').sort.each do |path|
  ss = sites_of.call(path, 'build')
  next if ss.empty?
  lines = File.binread(path).force_encoding('UTF-8').split(/(?<=\n)/)
  k = lines.index { |l| l =~ /\Atest build =/ }
  unless k
    warn "#{path}: no `test build =` (#{ss.size} sites left alone)"
    next
  end
  edit(path, dry) do |ls|
    ss.each { |ln, col| revert_site(ls, ln, col) }
    ls.insert(k, "test :: ([String] -> IO ()) -> IO ()\n")
    # the names the signature needs, in the fork's preamble style
    has = ->(name) { ls.any? { |l| l =~ /\A\s*import\s/ && (l =~ /\A\s*import\s+Prelude\s*$/ || l =~ /\(.*(?<![\w'.])#{name}(?![\w']).*\)/) } }
    unless has.call('String')
      pre_end = ls.index { |l| l =~ /\Aimport (Development\.Shake|Test\.Type|General\.|System\.FilePath|Control\.Concurrent|Data\.List$|Control\.Monad$)/ } or raise "#{path}: no author import"
      pre_end -= 1 while pre_end.positive? && ls[pre_end - 1].strip.empty?
      ls.insert(pre_end, "import Data.String (String)\n")
    end
    unless has.call('IO')
      unless add_item(ls, /\A\s*import System\.IO \(/, 'IO')
        pre_end = ls.index { |l| l =~ /\Aimport (Development\.Shake|Test\.Type|General\.|System\.FilePath|Control\.Concurrent|Data\.List$|Control\.Monad$)/ } or raise "#{path}: no author import"
        pre_end -= 1 while pre_end.positive? && ls[pre_end - 1].strip.empty?
        ls.insert(pre_end, "import System.IO (IO)\n")
      end
    end
  end
  puts "#{path}: signature, #{ss.size} sites reverted"
end

# conc066
edit('testsuite/tests/concurrent/should_run/conc066.hs', dry) do |ls|
  sites_of.call('testsuite/tests/concurrent/should_run/conc066.hs', 'restore').each { |ln, col| revert_site(ls, ln, col) }
  k = ls.index { |l| l.start_with?('loop restore = do') } or raise 'conc066: loop'
  ls.insert(k, "loop :: (IO () -> IO ()) -> IO ()\n")
  add_item(ls, /\Aimport System\.IO \(/, 'IO') or raise 'conc066: System.IO'
end

# hTell001
edit('libraries/base/tests/hTell001.hs', dry) do |ls|
  sites_of.call('libraries/base/tests/hTell001.hs', 'a').each { |ln, col| revert_site(ls, ln, col) }
  %w[recordDoAndRepos3 recordDoAndRepos2 recordDoAndRepos].each do |f|
    k = ls.index { |l| l.start_with?("#{f} h a = do") } or raise "hTell001: #{f}"
    ls.insert(k, "#{f} :: Handle -> IO () -> IO ()\n")
  end
end

# rebindable2
edit('testsuite/tests/rebindable/rebindable2.hs', dry) do |ls|
  sites_of.call('testsuite/tests/rebindable/rebindable2.hs', 'f').each { |ln, col| revert_site(ls, ln, col) }
  k = ls.index { |l| l =~ /\A\s+test_do f g = do/ } or raise 'rebindable2: test_do'
  ls.insert(k, "        test_do :: TM () -> TM (Maybe a) -> TM a;\n")
end

# num005: present builds its [()] with sequence
edit('libraries/base/tests/Numeric/num005.hs', dry) do |ls|
  sites_of.call('libraries/base/tests/Numeric/num005.hs', 'present').each { |ln, col| revert_site(ls, ln, col) }
  k = ls.index { |l| l =~ /\A\s+sequence \(map \(\\ v -> putStr/ } or raise 'num005: sequence'
  ls[k] = ls[k].sub('sequence (map', 'sequence_ (map')
  k = ls.index { |l| l == "import Control.Monad (sequence)\n" } or raise 'num005: import'
  ls[k] = "import Control.Monad (sequence_)\n"
end

# cmp64: testInts and testWords end in `sequence tests`
edit('testsuite/tests/cmm/should_run/cmp64.hs', dry) do |ls|
  %w[testInts testWords].each { |h| sites_of.call('testsuite/tests/cmm/should_run/cmp64.hs', h).each { |ln, col| revert_site(ls, ln, col) } }
  n = 0
  ls.each_with_index { |l, i| if l == "    sequence tests\n" then ls[i] = "    sequence_ tests\n"; n += 1 end }
  raise "cmp64: #{n} sequence tests lines" unless n == 2
end

puts "#{LOG.size} files #{dry ? 'would be ' : ''}edited"
