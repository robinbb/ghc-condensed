# frozen_string_literal: true
Dir.chdir('/home/anon/repos/robinbb/ghc-condensed')
def rep(s, old, new, what)
  abort "#{what}: #{s.scan(old).size} matches" unless s.scan(old).size == 1
  s.sub(old) { new }
end
def wrap(b)
  out = []
  cur = +''
  b.split(/\s+/).each do |w|
    if cur.empty? then cur = w.dup
    elsif cur.size + 1 + w.size <= 76 then cur << ' ' << w
    else out << cur; cur = w.dup
    end
  end
  out << cur
  out.join("\n")
end
p = '_build-work/commit-copt.txt'
paras = File.read(p).split("\n\n")
i = paras.index { |x| x.include?('VERIFY') } or abort 'no VERIFY'
b = paras[i].gsub("\n", ' ')
b = rep(b, 'VERIFY.', "The restructuring changes no output: the committed compiler and this one compile the SIMD tests under two instruction sets and 100 compiler modules at -O2 to byte-identical assembly (288 files) and allocate the same to the hundredth of a percent over those 294 compilations (`tools/asm-diff.rb`, the limit pinned to 10,000 on both sides).", 'verify')
b = rep(b, 'Build: incremental, BUILD s, 0 warnings up;', 'Build: incremental, 344 s, 0 warnings up;', 'build')
paras[i] = wrap(b)
File.write(p, paras.join("\n\n"))
puts 'draft filled'
m = '/home/anon/.claude/projects/-home-anon-repos-robinbb-ghc-condensed/memory/pmcheck-limit-error.md'
s = File.read(m)
s = rep(s, "not residency.\n", "not residency. Differential test of the restructuring against the committed compiler (headghc = ca204df2f5, snapshotted from the build root before the edit): 288 assembly files identical, allocation identical; the round's build 344 s, 0 warnings up, hand check passed.\n", 'memory')
File.write(m, s)
puts 'memory noted'
