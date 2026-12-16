# Import lists of the corpus naming head/tail/init/last from the list
# modules (an item or a hiding entry is now an error), and bare uses in
# modules importing Prelude or Data.List whole, for a look.
MODS = /\A(Prelude|Data\.List|GHC\.List|GHC\.OldList|GHC\.Internal\.List|GHC\.Internal\.Data\.List|Data\.OldList)\z/
NAMES = /(?<![.\w'#])(head|tail|init|last)(?![\w'#])/
files = `rg --files external-packages -g '*.hs' -g '*.lhs' -g '*.hsc' -g '*.x' -g '*.y' -g '!external-packages/dist/**'`.split("\n")
items = []
hidings = []
uses = []
files.each do |f|
  s = File.read(f, encoding: 'UTF-8').scrub
  s = s.lines.map { |l| l.start_with?('> ') ? l[2..] : (l =~ /\A>/ ? l[1..] : l) }.join if f.end_with?('.lhs')
  whole = false
  s.scan(/^import\s+(qualified\s+)?([\w.]+)(\s+qualified)?(?:\s+as\s+[\w.]+)?(\s+hiding)?\s*(\((?:[^()]|\([^()]*\))*\))?/m) do |q, mod, q2, hid, list|
    next unless mod =~ MODS
    if list.nil?
      whole = true unless q || q2
      next
    end
    names = list.scan(NAMES).flatten.uniq
    next if names.empty?
    (hid ? hidings : items) << "#{f}: #{mod} #{hid ? 'hiding ' : ''}#{names.join(',')}"
    whole = true if hid && !q && !q2
  end
  next unless whole
  code = s.gsub(%r{\{-.*?-\}}m, '').lines.reject { |l| l =~ /^\s*--/ }
  defined = code.map { |l| l[/\A(head|tail|init|last)\b/] }.compact.uniq
  code.each_with_index do |l, i|
    l2 = l.gsub(/"(?:[^"\\]|\\.)*"/, '""').sub(/--.*/, '')
    l2.scan(NAMES).flatten.uniq.each do |n|
      next if defined.include?(n)
      uses << "#{f}:#{i + 1}: #{n}: #{l.strip[0, 90]}"
    end
  end
end
puts "ITEMS #{items.size}"; puts items.map { |x| x.sub('external-packages/', '') }
puts "HIDING #{hidings.size}"; puts hidings.map { |x| x.sub('external-packages/', '') }
puts "USES #{uses.size}"; puts uses.map { |x| x.sub('external-packages/', '') }
