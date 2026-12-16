# frozen_string_literal: true
# For each file edited this round: an import item naming a conversion
# (plain or inside a class sub-list) while the name no longer occurs in code.
NAMES = %w[fromIntegral realToFrac toInteger toRational]
# Arguments name the files to scan; without any, the files edited since HEAD.
files = ARGV.empty? ? `git diff --name-only HEAD -- . ':!external-packages/manifest.yaml'`.split("\n") : ARGV
files = files.select { |f| f =~ /\.l?hsc?\z/ && File.file?(f) }
files.each do |f|
  src = File.read(f, encoding: 'UTF-8', invalid: :replace)
  # mask comments and strings crudely: line comments, block comments
  # masks: block comments, char literals (a '"' would unbalance the string
  # mask), strings within one line, line comments
  code = src.gsub(/\{-.*?-\}/m) { |m| m.gsub(/\S/, ' ') }
            .gsub(/(?<![\w'])'(?:[^'\\\n]|\\[^\n]|\\\d+)'/, "' '")
            .gsub(/"(?:[^"\\\n]|\\.)*"/, '""').gsub(/--.*$/, '')
  lines = code.lines
  imp = []; i = 0
  while i < lines.size
    if lines[i] =~ /\A\s*import\b/
      j = i; blk = lines[i]
      while j + 1 < lines.size && lines[j + 1] =~ /\A\s+\S/ && lines[j + 1] !~ /\A\s*import\b/
        j += 1; blk += lines[j]
      end
      imp << [i + 1, blk]; (i..j).each { |k| lines[k] = "\n" }; i = j
    end
    i += 1
  end
  rest = lines.join
  NAMES.each do |n|
    hits = imp.select { |_, b| b =~ /\(.*\b#{n}\b.*\)/m }
    next if hits.empty? || rest =~ /(?<![\w'.])#{n}(?![\w'])/
    hits.each { |ln, b| puts "#{f}:#{ln}: #{n} imported, unused: #{b.lines.first.strip[0, 90]}" }
  end
end
