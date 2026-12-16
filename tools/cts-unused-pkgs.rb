# frozen_string_literal: true
# Unused-package errors of cabal-testsuite fixtures (2026-12-15): a
# component that depends on a package none of its modules imports. As in
# the corpus (no component opts down), a module of the component imports a
# module of the package empty, `import M ()`, which counts the package as
# used and brings nothing into scope.
#   ruby tools/cts-unused-pkgs.rb UP.tsv [--apply]
#     (UP.tsv: test, home unit, packages, from a run's log)
ROOT = File.expand_path('../libraries/Cabal/cabal-testsuite', __dir__)
KNOWN = { 'directory' => 'System.Directory', 'containers' => 'Data.Map', 'bytestring' => 'Data.ByteString',
          'process' => 'System.Process', 'filepath' => 'System.FilePath' }.freeze
apply = ARGV.include?('--apply')
def stanzas(cabal)
  out = []
  cur = nil
  File.readlines(cabal).each do |l|
    if l =~ /\A(library|executable|test-suite|benchmark|foreign-library)\b\s*(\S*)/i
      cur = { kind: $1.downcase, name: $2, fields: Hash.new { |h, k| h[k] = +'' } }
      out << cur
    elsif l =~ /\A\S/
      cur = nil
    elsif cur && l =~ /\A\s+([\w-]+)\s*:\s*(.*)/
      @field = $1.downcase
      cur[:fields][@field] << ' ' << $2
    elsif cur && @field && l =~ /\A\s+\S/
      cur[:fields][@field] << ' ' << l.strip
    end
  end
  out
end
def mods(s) = s[:fields]['exposed-modules'].split(/[\s,]+/).reject(&:empty?)
# the package a cabal file describes: its name field
def pkg_name(c) = File.read(c)[/^name\s*:\s*(\S+)/i, 1] || File.basename(c, '.cabal')
done = {}
File.readlines(ARGV[0]).each do |line|
  test, unit, pkgs = line.chomp.split("\t")
  dir = File.join(ROOT, File.dirname(test))
  pkgnames = pkgs.to_s.scan(/(\S+?)-[\d.]+\[/).flatten.uniq
  cabals = Dir.glob(File.join(dir, '**', '*.cabal'))
  # the unit: NAME-VER[-inplace][-COMP] or NAME-VER-HASH
  m = unit.match(/\A(.+?)-([\d.]+)(?:-inplace)?(?:-(.+))?\z/) or (puts "HAND #{test}: unit #{unit}"; next)
  pname, comp = m[1], m[3]
  cabal = cabals.find { |c| pkg_name(c) == pname && !c.include?('/repo/') } ||
          cabals.find { |c| pkg_name(c) == pname } or (puts "HAND #{test}: no #{pname}.cabal"; next)
  sts = stanzas(cabal)
  st = comp ? sts.find { |s| s[:name] == comp } : sts.find { |s| s[:kind] == 'library' && s[:name].empty? }
  st ||= sts.find { |s| s[:kind] == 'library' && s[:name].empty? } if comp && comp =~ /\A\w{20,}\z/
  st or (puts "HAND #{test}: no stanza #{comp.inspect} in #{cabal}"; next)
  srcdirs = st[:fields]['hs-source-dirs'].split(/[\s,]+/).reject(&:empty?)
  srcdirs = ['.'] if srcdirs.empty?
  cand = []
  cand << st[:fields]['main-is'].strip unless st[:fields]['main-is'].strip.empty?
  (mods(st) + st[:fields]['other-modules'].split(/[\s,]+/).reject(&:empty?)).each { |mn| cand << mn.tr('.', '/') + '.hs' }
  src = cand.lazy.flat_map { |c| srcdirs.map { |d| File.join(File.dirname(cabal), d, c) } }.find { |p| File.file?(p) } or
    (puts "HAND #{test}: no source for #{st[:kind]} #{st[:name]} in #{cabal}"; next)
  imports = pkgnames.map do |pn|
    if KNOWN[pn] then KNOWN[pn]
    else
      dc = cabals.find { |c| pkg_name(c) == pn && !c.include?('/repo/') } || cabals.find { |c| pkg_name(c) == pn }
      if dc
        ds = stanzas(dc)
        lib = ds.find { |s| s[:kind] == 'library' && s[:name].empty? }
        # a package-internal sublibrary: the unit names it
        sub = pkgs[/#{Regexp.escape(pn)}-[\d.]+\[\S*?-([a-z][\w-]*)\]/, 1]
        lib = ds.find { |s| s[:kind] == 'library' && s[:name] == sub } if pn == pname && sub
        lib && mods(lib).first
      end
    end
  end
  if imports.any?(&:nil?) then puts "HAND #{test}: no module for #{pkgnames.zip(imports).select { |_, i| i.nil? }.map(&:first).join(',')}"; next end
  key = [src, imports]
  next if done[key]
  done[key] = true
  lines = File.readlines(src)
  new = imports.reject { |i| lines.any? { |l| l =~ /\Aimport\s+(qualified\s+)?#{Regexp.escape(i)}\b/ } }.map { |i| "import #{i} ()\n" }
  next if new.empty?
  last = lines.rindex { |l| l =~ /\Aimport\s/ }
  hdr = lines.index { |l| l =~ /\A(module|signature)\b/ }
  at = if last then last + 1
       elsif hdr then (hdr...lines.size).find { |k| lines[k] =~ /\bwhere\b/ } + 1
       else lines.index { |l| l !~ /\A\s*(\{-#|--|#|\z)/ } || 0
       end
  lines.insert(at, *new)
  File.write(src, lines.join) if apply
  puts "#{apply ? 'EDIT' : 'WOULD'} #{src.delete_prefix(ROOT + '/')}: #{new.map(&:strip).join('; ')}"
end
