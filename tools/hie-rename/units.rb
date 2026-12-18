#!/usr/bin/env ruby
# frozen_string_literal: true
#
# Typecheck units (DIR|FILE,FILE|FLAGS) with a still-flagged compiler
# (G below: the measurement root's), HIE written, and write their dumps
# and sites with absolute paths: the sources the sweep cannot reach (plugin
# packages, ghc-api programs) that a testsuite run reports.
#
#   units.rb HIE-NAMES OUTDIR UNIT...
require 'open3'
require 'fileutils'
G = '/home/anon/repos/robinbb/ghc-condensed/_build-measure/stage1/bin/ghc'
hn, out, *units = ARGV  # unit: dir|file1,file2|extra flags
FileUtils.mkdir_p(out)
File.open(File.join(out, 'dump.tsv'), 'w') do |d|
  File.open(File.join(out, 'sites.tsv'), 'w') do |st|
    units.each_with_index do |u, k|
      dir, files, flags = u.split('|', 3)
      od = File.join(out, k.to_s)
      FileUtils.rm_rf(od)
      FileUtils.mkdir_p(od)
      o, s = Open3.capture2e('timeout', '300', G, '--make', '-fno-code', '-fwrite-ide-info', '-package', 'ghc', '-w', '-Wname-shadowing',
                             '-i.', *flags.to_s.split, '-outputdir', od, *files.split(','), chdir: dir)
      File.write(File.join(od, 'output.txt'), o)
      sites = o.scan(/^(\S+):\d+:\d+: warning: \[GHC-63397\]/).size
      errs = o.lines.grep(/: error:/).size
      puts "#{dir} #{files[0, 60]}: exit #{s.exitstatus} sites #{sites} errors #{errs}"
      hies = Dir.glob(File.join(od, '**', '*.hie'))
      unless hies.empty?
        x, _ = Open3.capture2(hn, *hies)
        x.each_line do |l|
          a = l.chomp.split("\t", -1)
          next unless a.size == 10
          a[1] = File.expand_path(a[1], dir); a[9] = File.expand_path(a[9], dir)
          d.puts a.join("\t")
        end
      end
      y, _ = Open3.capture2('ruby', '/home/anon/repos/robinbb/ghc-condensed/tools/hie-rename/sites.rb', dir, File.join(od, 'output.txt'))
      st.write y
    end
  end
end
