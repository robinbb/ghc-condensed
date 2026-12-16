# frozen_string_literal: true
# The manifest's `patched` field for the MonoLocalBinds removal (2026-12-15):
# per corpus package edited for the five flags, a sentence from the table
# below, with the copies that carry the same edit.
#   manifest-dp.rb CHANGED.txt [--dry]
require 'yaml'
require 'set'
ROOT = '/home/anon/repos/robinbb/ghc-condensed'
Dir.chdir(ROOT)
dry = ARGV.delete('--dry')
MANIFEST = 'external-packages/manifest.yaml'
pkgs = YAML.load_file(MANIFEST)['packages'].select { |e| e['path'] }
def entry_for(pkgs, rel)
  own = pkgs.select { |x| rel.start_with?(x['path'] + '/') }.max_by { |x| x['path'].size }
  return [own, nil] if own
  if (m = rel.match(%r{\Aprojects/([^/]+)/vendored/([^/]+)-[0-9][^/]*/}))
    e = pkgs.find { |x| x['name'] == m[2] && !x['project'] } || pkgs.find { |x| x['name'] == m[2] }
    unless e
      roots = pkgs.select { |x| x['project'] == m[1] && x['role'] == 'root' }
      roots = roots.select { |x| x['name'] == 'cabal-install' } if m[1] == 'cabal'
      return [nil, m[1]] unless roots.size == 1
      e = roots.first
    end
    return [e, m[1]]
  end
  [nil, nil]
end
GEN = "a local binding without a type signature is generalised only when every free variable it mentions is closed in this compiler (MonoLocalBinds is hard-coded on), so the local bindings of %s that are used at more than one type, or passed where a polymorphic argument is expected, take signatures, with a forall on the enclosing signature where theirs mention its type variables"
EXTRA = {
  "ShellCheck" => "; Formatter.Diff\x27s `fromIntegral` on the array bound, an identity once the local array is monomorphic, is dropped with its import item",
  "cabal-doctest" => ", one per Cabal version under CPP, since the main-is path type changed in Cabal 3.14",
}
SPECIAL = {
  "weigh" => "a local pattern binding is generalised only when its free variables are closed in this compiler (MonoLocalBinds is hard-coded on), so Weigh\x27s binding of the WEIGH_CASE label and path, whose element type it no longer generalises, becomes a case on `[String]` with an error alternative",
  "haskell-src-meta" => "template-haskell has no `MonoLocalBinds` constructor in this compiler, so Extensions.hs maps haskell-src-exts\x27s to `Nothing` and drops the reverse mapping",
}
IDENT = "a local binding without a type signature is generalised only when every free variable it mentions is closed in this compiler (MonoLocalBinds is hard-coded on), so the `fromIntegral` of %s that a now-monomorphic local makes an identity, an error here, is dropped"
IDENT_ONLY = %w[crypto-api bloomfilter base64-bytestring SHA warp statistics]
IDENT_EXTRA = "; a `fromIntegral` that a now-monomorphic local makes an identity, an error here, is dropped too"
SPECIAL["primitive"] = "a local binding without a type signature is generalised only when every free variable it mentions is closed in this compiler (MonoLocalBinds is hard-coded on), so the derivePrim macro of Data.Primitive.Types gives its local sizes `i` and `n` the signature `Num t => t` they were generalised to, since an instance whose setter takes an Int would otherwise convert an Int to itself, an error, and the module imports Num"
def modname(path)
  parts = path.sub(/\.(l?hs|hsc)\z/, "").split("/")
  parts.shift while parts.size > 1 && parts.first =~ /\A[a-z]/
  parts.join(".")
end
SKIPPED = []
info = Hash.new { |h, k| h[k] = { mods: Set.new, copies: Set.new } }
File.readlines(ARGV[0]).map(&:chomp).reject(&:empty?).each do |path|
  rel = path.sub("external-packages/", "")
  e, copy = entry_for(pkgs, rel)
  (SKIPPED << rel; next) unless e
  next if e["source"] && e["source"]["tree"]
  inner = copy ? rel.sub(%r{\Aprojects/[^/]+/vendored/[^/]+/}, "") : rel.sub(e["path"] + "/", "")
  info[e["name"]][:mods] << modname(inner)
  info[e["name"]][:copies] << copy if copy
end
def list(xs)
  xs = xs.to_a.sort
  xs.size == 1 ? xs[0] : xs[0..-2].join(", ") + " and " + xs[-1]
end
info.each do |name, i|
  i[:text] = SPECIAL[name] || (IDENT_ONLY.include?(name) ? format(IDENT, list(i[:mods])) : format(GEN, list(i[:mods])) + (EXTRA[name] || "") + (%w[RSA JuicyPixels git-annex].include?(name) ? IDENT_EXTRA : ""))
end
def wrap(text, indent = 4, width = 76)
  out = []
  line = +''
  text.split.each do |w|
    if line.empty? then line = w.dup
    elsif indent + line.size + 1 + w.size <= width then line << ' ' << w
    else out << line; line = w.dup
    end
  end
  out << line unless line.empty?
  out.map { |l| (' ' * indent) + l }
end
lines = File.readlines(MANIFEST)
info.sort.each do |name, i|
  parts = [i[:text]]
  copies = i[:copies].to_a.sort
  parts << "the #{copies.join(', ')} #{copies.size == 1 ? 'copy carries' : 'copies carry'} the same edit" unless copies.empty?
  sentence = 'Later hunk: ' + parts.join('; ') + '.'
  start = lines.index { |l| l == "- name: #{name}\n" } or abort "entry #{name} not found"
  stop = ((start + 1)...lines.size).find { |k| lines[k].start_with?('- name: ') } || lines.size
  pat = (start...stop).find { |k| lines[k] =~ /\A  patched: >-\s*\z/ }
  if pat
    k = pat + 1
    k += 1 while k < stop && lines[k].start_with?('    ')
    lines.insert(k, *wrap(sentence).map { |l| l + "\n" })
  else
    k = stop
    k -= 1 while k > start && lines[k - 1].strip.empty?
    lines.insert(k, "  patched: >-\n", *wrap(sentence).map { |l| l + "\n" })
  end
  puts "#{name}: #{sentence[0, 100]}..."
end
File.write(MANIFEST, lines.join) unless dry
puts "#{info.size} entries #{dry ? 'would be ' : ''}updated; #{SKIPPED.size} vendored files without an entry skipped: #{SKIPPED.join(' ')}"
