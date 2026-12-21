# frozen_string_literal: true
# Text masking shared by the dead-code tools (leftovers.rb, weed.rb).

# --- masking --------------------------------------------------------------

# Blanks comments (nested block comments and pragmas included), string
# literals and character literals, keeping newlines and columns.
def mask(src)
  out = src.dup
  i = 0
  n = src.size
  depth = 0
  while i < n
    c = src[i]
    if depth.positive?
      if src[i, 2] == '{-'
        depth += 1; out[i] = ' '; out[i + 1] = ' '; i += 2; next
      elsif src[i, 2] == '-}'
        depth -= 1; out[i] = ' '; out[i + 1] = ' '; i += 2; next
      end
      out[i] = ' ' unless c == "\n"
      i += 1
      next
    end
    if src[i, 2] == '{-'
      depth = 1; out[i] = ' '; out[i + 1] = ' '; i += 2; next
    end
    if src[i, 2] == '--' && (i.zero? || src[i - 1] !~ /[!#$%&*+.\/<=>?@\\^|~:-]/)
      j = i
      j += 1 while j < n && src[j] == '-'
      if j >= n || src[j] !~ /[!#$%&*+.\/<=>?@\\^|~:]/
        j = src.index("\n", i) || n
        (i...j).each { |k| out[k] = ' ' }
        i = j
        next
      end
    end
    if c == '"'
      j = i + 1
      while j < n && src[j] != '"'
        j += 1 if src[j] == '\\'
        j += 1
      end
      (i..[j, n - 1].min).each { |k| out[k] = ' ' unless src[k] == "\n" }
      i = j + 1
      next
    end
    if c == "'" && (i.zero? || src[i - 1] !~ /[\w']/)
      m = src[i..(i + 12)].match(/\A'(\\[^']+|[^\\'\n])'/)
      if m
        (i...(i + m[0].size)).each { |k| out[k] = ' ' }
        i += m[0].size
        next
      end
    end
    i += 1
  end
  out
end

# Blanks the module header's export list and every import declaration:
# a name listed there is not a use.
def mask_header(m)
  out = m.dup
  if (hm = out.match(/^module\b.*?\bwhere\b/m))
    (hm.begin(0)...hm.end(0)).each { |k| out[k] = ' ' unless out[k] == "\n" }
  end
  lines = out.lines
  in_import = false
  lines.map! do |l|
    if l =~ /\Aimport\b/
      in_import = true
      l.gsub(/[^\n]/, ' ')
    elsif in_import && l =~ /\A[ \t]+\S/
      l.gsub(/[^\n]/, ' ')
    else
      in_import = false if l =~ /\A\S/
      l
    end
  end
  lines.join
end

IDENT = /(?<![\w'])([A-Za-z_][\w']*)/

def tokens(text)
  text.scan(IDENT).flatten
end
