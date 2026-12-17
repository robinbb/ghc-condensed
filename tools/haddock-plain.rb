# frozen_string_literal: false
# Make the documentation comments at the given sites ordinary: `-- | x`
# and `-- ^ x` become `-- x`, and the comment's continuation lines (same
# column, `--` then three spaces or more) lose the two columns the marker
# took. A site whose comment starts otherwise (`-- *`, `-- $`, `-- ^^`) is
# printed for a hand edit. Re-scan afterwards with haddock-scan.rb.
#   haddock-plain.rb SITES   (lines "path:line:col CODE", repo-relative)
hand = []
ARGF.each_line do |l|
  f, n, c = l.split(' ')[0].split(':')
  n = n.to_i
  c = c.to_i
  src = File.readlines(f)
  line = src[n - 1]
  rest = line[(c - 1)..]
  unless rest =~ /\A-- [|^] /
    hand << l
    next
  end
  src[n - 1] = line[0...(c - 1)] + rest.sub(/\A-- [|^] /, '-- ')
  i = n
  while i < src.size && src[i][(c - 1)..]&.start_with?('--   ') &&
        src[i][0...(c - 1)].strip.empty?
    src[i] = src[i][0...(c - 1)] + src[i][(c - 1)..].sub(/\A--  /, '--')
    i += 1
  end
  File.write(f, src.join)
end
puts hand
