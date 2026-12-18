#!/usr/bin/env ruby
# frozen_string_literal: true
#
# The HIE dumps and shadowing sites of a build-warnings/sweep.rb --hie run:
# each task directory's HIE files dumped by HieNames with paths made
# absolute against the task's cwd, and its output's sites (sites.rb).
#
#   sweep-dump.rb SWEEP-OUT HIE-NAMES DUMP SITES
require 'open3'
out, hn, dump, sites = ARGV
File.open(dump, 'w') do |d|
  File.open(sites, 'w') do |st|
    Dir.glob(File.join(out, 'o', '*')).each do |od|
      txt = File.join(od, 'output.txt')
      next unless File.file?(txt)
      cwd = File.foreach(txt).first.to_s[/\Acwd: (.*)/, 1] or next
      hies = Dir.glob(File.join(od, '**', '*.hie'))
      unless hies.empty?
        o, _ = Open3.capture2(hn, *hies)
        o.each_line do |l|
          a = l.chomp.split("\t", -1)
          next unless a.size == 10
          a[1] = File.expand_path(a[1], cwd)
          a[9] = File.expand_path(a[9], cwd)
          d.puts a.join("\t")
        end
      end
      s, _ = Open3.capture2('ruby', 'tools/hie-rename/sites.rb', cwd, txt)
      st.write s
    end
  end
end
