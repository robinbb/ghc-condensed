#!/usr/bin/env ruby
# frozen_string_literal: true
#
# The shape the fork's incomplete-uni-patterns rewrite of 2026-12-07 wrote
# into grammar actions, `let (l, s) = case e of { Loc l (Tok s) -> (l, s);
# _ -> error ".." }`, binds the let's names again in the alternative, a
# shadowing error now. A grammar's action code has no HIE positions of its
# own, so this rewrites the shape by text: the variables of the let's tuple
# are primed in the first alternative's pattern and result; so is the
# one-variable form, `let x = case e of { [x, _] -> x; ... }`.
#
#   ruby tools/hie-rename/tuple-case.rb [--dry] FILE...
dry = ARGV.delete('--dry')
SHAPE = /(let\s*\{?\s*\(([^()]*)\) = case .+? of \{ )(.+?)( -> )\(([^()]*)\)(;)/
# a later binding of the same let block, on a line of its own
SHAPE2 = /(^[>\s]*\(([^()]*)\) = case .+? of \{ )(.+?)( -> )\(([^()]*)\)(;)/
# the one-variable form, `let x = case e of { [x, _] -> x; ...`
SHAPE1 = /(let\s*\{?\s*([a-z_][\w']*) = case .+? of \{ )(.+?)( -> )([a-z_][\w']*)(;)/
ARGV.each do |f|
  s = File.read(f, encoding: "UTF-8")
  s.force_encoding("ISO-8859-1") unless s.valid_encoding?
  orig = s.dup
  n = 0
  s = s.gsub(SHAPE) do
    pre, vars, pat, arrow, res, semi = $1, $2, $3, $4, $5, $6
    names = vars.split(',').map(&:strip).reject { |v| v.start_with?('_') }
    prime = ->(t) { names.reduce(t) { |acc, v| acc.gsub(/(?<![\w'])#{Regexp.escape(v)}(?![\w'])/) { "#{v}'" } } }
    n += 1
    "#{pre}#{prime.(pat)}#{arrow}(#{prime.(res)})#{semi}"
  end
  s = s.gsub(SHAPE2) do
    pre, vars, pat, arrow, res, semi = $1, $2, $3, $4, $5, $6
    names = vars.split(',').map(&:strip).reject { |v| v.start_with?('_') }
    next $& unless res.split(',').map(&:strip).reject { |v| v.start_with?('_') } == names
    prime = ->(t) { names.reduce(t) { |acc, v| acc.gsub(/(?<![\w'])#{Regexp.escape(v)}(?![\w'])/) { "#{v}'" } } }
    n += 1
    "#{pre}#{prime.(pat)}#{arrow}(#{prime.(res)})#{semi}"
  end
  s = s.gsub(SHAPE1) do
    pre, var, pat, arrow, res, semi = $1, $2, $3, $4, $5, $6
    next $& unless res == var
    n += 1
    "#{pre}#{pat.gsub(/(?<![\w'])#{Regexp.escape(var)}(?![\w'])/) { "#{var}'" }}#{arrow}#{var}'#{semi}"
  end
  File.binwrite(f, s) unless dry || s == orig
  puts "#{f}: #{s == orig ? 0 : n}"
end
