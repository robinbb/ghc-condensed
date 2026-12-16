# frozen_string_literal: true
# Sites of compiler errors in a cabal-testsuite run, mapped back to the
# fixture sources (2026-12-15). The harness copies a test's directory to a
# temporary one and prints a failing test's output as a block that ends in
# "*** unexpected failure for PackageTests/.../X.test.hs"; an error's path
# is relative to the compilation's directory there, or absolute under it.
# Each is resolved to the unique file under the test's own directory whose
# path ends with it; among several, to the one inside the package the block
# was building last ("Building ... for PKG-VER", the directory with
# PKG.cabal).
#
#   ruby tools/cts-sites.rb LOG > SITES.tsv
#     (test, file, line, col, code, first message line)
require 'json'
ROOT = File.expand_path('../libraries/Cabal/cabal-testsuite', __dir__)
buf = []
out = []
unresolved = Hash.new(0)
File.foreach(ARGV[0], encoding: 'UTF-8', invalid: :replace) do |raw|
  l = raw.sub(/\A  \| ?/, '')
  if (m = l.match(/^\*\*\* unexpected failure for (\S+)/))
    test = m[1]
    dir = File.dirname(test)
    files = Dir.glob(File.join(ROOT, dir, '**', '*')).select { |f| File.file?(f) }.map { |f| f.delete_prefix(ROOT + '/') }
    seen = {}
    buf.each_with_index do |bl, k|
      e = bl.match(/^(\S+?\.(?:hs|lhs|hsig|hs-boot|hsc|x|y)):(\d+):(\d+)(?:-\d+)?: error: \[GHC-(\d+)\]/) or next
      path, line, col, code = e.captures
      path = path.sub(%r{\A/tmp/[^/]+/cabal-testsuite-\d+/}, '').sub(%r{\A(\./|\.\./)+}, '')
      cands = files.select { |f| f.end_with?('/' + path) || f == path }
      cands = files.select { |f| File.basename(f) == File.basename(path) } if cands.empty?
      if cands.size > 1
        # several copies: take the package the block was building last
        pkg = buf[0...k].reverse.map { |x| x[/(?:Building|Preprocessing|Configuring) .*?\bfor ([A-Za-z][\w-]*?)-[\d.]+(?:\.\.\.)?\s*\z/, 1] }.compact.first
        if pkg
          owned = cands.select do |c|
            d = File.dirname(c)
            d = File.dirname(d) until d == '.' || d == dir || File.exist?(File.join(ROOT, d, "#{pkg}.cabal"))
            File.exist?(File.join(ROOT, d, "#{pkg}.cabal"))
          end
          cands = owned if owned.size == 1
        end
      end
      msg = (bl[/\]\s*(.*)$/, 1].to_s.strip.empty? ? buf[k + 1].to_s.strip : bl[/\]\s*(.*)$/, 1].strip)
      if cands.size == 1
        key = [cands[0], line, col, code]
        next if seen[key]
        seen[key] = true
        out << [test, cands[0], line, col, code, msg[0, 120]]
      else
        unresolved["#{test} #{path} (#{cands.size})"] += 1
      end
    end
    buf = []
  else
    buf << l.chomp
  end
end
out.uniq { |o| o[1..4] }.each { |o| puts o.join("\t") }
warn "unresolved: #{unresolved.size}"
unresolved.first(30).each { |k, _| warn "  #{k}" }
