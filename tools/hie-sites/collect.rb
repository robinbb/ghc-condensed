#!/usr/bin/env ruby
# frozen_string_literal: true
# Normalises the output of hie-sites (one TSV line per site, with the HIE
# file's path first) into repo-relative source paths, one line per site:
#   path  module  fn  kind  vL vC vEL vEC  aL aC aEL aEC
# The HIE file's directory says where the module was typechecked from:
#   _build-work/scan-hie/compiler/hie/**: the repository root; a site whose
#     span names another file (a happy or alex source) is listed under
#     that file;
#   _build-work/sweep-xp/o/<label>/**: the task's cwd from output.txt; a
#     mirror task maps back to the file under the repository;
#   _build-work/typecheck/<project>-<spec>/**: the component's source
#     directory from _build-work/scan-hie/corpus/components-*.tsv; a copy
#     under its mirror/ maps back to the package's file of the same
#     relative module path.
# Deduplicates by path and start position.
#   ruby collect.rb SITES.tsv... > all-sites.tsv
ROOT = '/home/anon/repos/robinbb/ghc-condensed'
comps = {}
Dir.glob(File.join(ROOT, '_build-work/scan-hie/corpus/components-*.tsv')).each do |ct|
  File.foreach(ct) do |l|
    project, spec, src, = l.chomp.split("\t")
    comps["#{project}-#{spec.tr(':', '-')}"] = src
  end
end
cwd_cache = {}
seen = {}
out = []
ARGV.each do |sites|
  File.foreach(sites) do |l|
    hie, src, modname, fn, kind, vl, vc, vel, vec, al, ac, ael, aec, spanfile = l.chomp.split("\t", -1)
    path = nil
    if hie.start_with?('_build-work/scan-hie/compiler/')
      path = spanfile && spanfile != src ? spanfile : src
    elsif hie =~ %r{\A_build-work/sweep-xp/o/([^/]+)/}
      odir = File.join(ROOT, '_build-work/sweep-xp/o', Regexp.last_match(1))
      cwd = cwd_cache[odir] ||= File.read(File.join(odir, 'output.txt'))[/\Acwd: (.*)$/, 1]
      label = File.read(File.join(odir, 'output.txt'))[/^label: (.*)$/, 1]
      f = spanfile && spanfile != src ? spanfile : src
      abs = File.expand_path(f, cwd)
      if label.start_with?('mirror:')
        rel = label.sub('mirror:', '')
        abs = File.join(ROOT, File.dirname(rel), File.basename(abs))
      end
      path = abs
    elsif hie =~ %r{\A_build-work/typecheck/([^/]+)/}
      comp = Regexp.last_match(1)
      srcdir = comps[comp] or abort "no component source for #{comp}"
      f = spanfile && spanfile != src ? spanfile : src
      abs = File.expand_path(f, srcdir)
      if abs.include?('/_build-work/typecheck/') && abs.include?('/mirror/')
        rel = abs.split('/mirror/', 2)[1]
        hits = Dir.glob(File.join(srcdir, '**', rel)).reject { |h| h.include?('/dist') }
        # a copy of a module generated at build time (alex's Parser.hs from
        # its Parser.y) has no original: the site stays under the copy
        abs = hits[0] if hits.size == 1
        warn "mirror copy #{abs}: #{hits.size} originals" unless hits.size == 1
      end
      path = abs
    else
      abort "unknown HIE location #{hie}"
    end
    path = File.realpath(path) rescue path
    path = path.sub("#{File.realpath(ROOT)}/", '')
    key = [path, vl.to_i, vc.to_i]
    next if seen[key]
    seen[key] = true
    out << [path, modname, fn, kind, vl, vc, vel, vec, al, ac, ael, aec]
  end
end
out.sort_by { |r| [r[0], r[4].to_i, r[5].to_i] }.each { |r| puts r.join("\t") }
