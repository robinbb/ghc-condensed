#!/usr/bin/env ruby
# frozen_string_literal: true

# The unused build-depends of every stage-1 package Hadrian builds, as
# -Wunused-packages reports them at the `ghc -M` step, without a build:
# the dependencies Hadrian passed are the `/* package */` blocks of the
# component's cabal_macros.h (the first block is the package itself,
# the `/* tool */` blocks are build tools), the modules actually
# imported are the .hi paths of its .dependencies.mk (written with
# -include-pkg-deps, after CPP, so for this platform), and the owner of
# each .hi path is the inplace package whose import-dirs contains it. A
# dependency counts as used when one of its own modules is imported, or
# a module it re-exports is imported under the re-exported name (a
# same-name re-export goes to the original unit when that unit is
# itself a dependency, as lookupModulePackage in GHC.Unit.State
# resolves it); a dependency with no exposed modules is exempt
# (#24120).
#
#   ruby build-warnings/intree-unused-packages.rb [BUILD_ROOT]
require 'set'
R = File.expand_path('..', __dir__)
root = File.expand_path(ARGV[0] || '_build-lateccs', R)
db = File.join(root, 'stage1', 'inplace', 'package.conf.d')
pkgroot = File.dirname(db)

Conf = Struct.new(:name, :id, :dirs, :exposed, :reexports)
confs = Dir.glob(File.join(db, '*.conf')).map do |f|
  fields = {}
  key = nil
  File.foreach(f) do |l|
    l = l.chomp
    if (m = l.match(/\A([a-z][a-z0-9-]*):\s*(.*)\z/))
      key = m[1]
      fields[key] = +m[2].to_s
    elsif key
      fields[key] << ' ' << l
    end
  end
  next unless fields['name'] && fields['id']
  dirs = fields['import-dirs'].to_s.split.map do |d|
    File.expand_path(d.sub('${pkgroot}', pkgroot))
  end
  exposed = []
  reexports = [] # [new name, original unit id, original module]
  fields['exposed-modules'].to_s.split(',').map(&:split).each do |ws|
    next if ws.empty?
    if ws[1] == 'from'
      unit, mod = ws[2].split(':', 2)
      reexports << [ws[0], unit, mod]
    else
      exposed << ws[0]
    end
  end
  Conf.new(fields['name'].strip, fields['id'].strip, dirs, exposed,
           reexports)
end.compact
by_name = confs.to_h { |c| [c.name, c] }
by_id = confs.to_h { |c| [c.id, c] }

# The package owning an interface file, and the module's name.
owner = lambda do |hi|
  p = File.expand_path(hi, R)
  c = confs.find { |x| x.dirs.any? { |d| p.start_with?(d + '/') } }
  d = c && c.dirs.find { |x| p.start_with?(x + '/') }
  [c, d && p.sub(d + '/', '').sub(/\.hi\z/, '').tr('/', '.')]
end

IMPORT = /^\s*import\s+(?:qualified\s+)?(?:safe\s+)?(?:"[^"]+"\s+)?
          ([A-Z][\w.]*)/x

rows = []
mks = Dir.glob(File.join(root, 'stage1', '**', '.dependencies.mk')).sort
mks.each do |mk|
  dir = File.dirname(mk)
  macros = Dir.glob(File.join(dir, 'build', '**', 'autogen',
                              'cabal_macros.h')).first
  next unless macros
  blocks = File.readlines(macros).filter_map do |l|
    l[%r{\A/\* package (\S+)-[0-9][0-9.]* \*/}, 1]
  end
  self_name = blocks.first
  deps = blocks.drop(1).uniq
  hi = File.readlines(mk).filter_map { |l| l[/:\s*(\S+\.hi)\s*\z/, 1] }.uniq
  used = Set.new            # package names with an own module imported
  imported = Set.new        # [unit id, original module name]
  hi.each do |h|
    c, m = owner.call(h)
    next unless c
    used << c.name
    imported << [c.id, m]
  end
  home = dir.sub("#{root}/stage1/", '')
  # the names the package's own sources import, for re-exports
  srcs = Dir.glob(File.join(R, home, '**', '*.{hs,lhs,hsc,x,y}'))
            .reject { |p| p.include?('/dist') }
  import_names = srcs.flat_map do |p|
    File.read(p, encoding: 'UTF-8', invalid: :replace, undef: :replace)
        .scan(IMPORT).flatten
  end.to_set
  unused = []
  deps.each do |d|
    c = by_name[d]
    unless c
      unused << "#{d}?"
      next
    end
    next if c.exposed.empty? && c.reexports.empty?
    next if used.include?(c.name)
    reexp_used = c.reexports.any? do |new_name, unit, mod|
      orig = by_id[unit]
      imported.include?([unit, mod]) && import_names.include?(new_name) &&
        (new_name != mod || !(orig && deps.include?(orig.name)))
    end
    next if reexp_used
    unused << c.name
  end
  rows << [home, self_name, deps.size, unused]
end
rows.each do |h, s, n, u|
  puts "#{h} (#{s}): #{n} deps#{u.empty? ? '' : ', unused: ' + u.join(' ')}"
end
puts "#{rows.size} packages, " \
     "#{rows.count { |_, _, _, u| !u.empty? }} with an unused dependency"
