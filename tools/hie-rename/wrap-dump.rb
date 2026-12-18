#!/usr/bin/env ruby
# frozen_string_literal: true
#
# The sites and HIE dumps of a make-wrap-root-ns.rb corpus build: for each
# invocation log with a shadowing warning, its sites (sites.rb against the
# logged cwd) and its HIE directory dumped by HieNames, paths made absolute.
#
#   wrap-dump.rb LOGDIR HIE-NAMES DUMP SITES
require 'open3'
logdir, hn, dump, sites = ARGV
File.open(dump, 'w') do |d|
  File.open(sites, 'w') do |st|
    Dir.glob(File.join(logdir, '*.log')).each do |log|
      text = File.binread(log).force_encoding('UTF-8').scrub
      next unless text.include?('GHC-63397')
      cwd = text.lines.first.chomp
      hie = text[/^hiedir: (.*)$/, 1]
      if hie && File.directory?(hie)
        hies = Dir.glob(File.join(hie, '**', '*.hie'))
        o, = Open3.capture2(hn, *hies) unless hies.empty?
        o.to_s.each_line do |l|
          a = l.chomp.split("\t", -1)
          next unless a.size == 10
          a[1] = File.expand_path(a[1], cwd)
          a[9] = File.expand_path(a[9], cwd)
          d.puts a.join("\t")
        end
      end
      s, = Open3.capture2('ruby', File.join(__dir__, 'sites.rb'), cwd, log)
      st.write s
    end
  end
end
