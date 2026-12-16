# For each corpus file edited this round, find the other copies of the same
# package file (same package name, same path within the package) whose HEAD
# text equals the edited file's HEAD text, and report those that differ from
# the edited working text; with --apply, copy the edited text over.
require 'yaml'
Dir.chdir('/home/anon/repos/robinbb/ghc-condensed/external-packages')
apply = ARGV.delete('--apply')
pkgs = YAML.load_file('manifest.yaml')['packages'].select { |e| e['path'] }
dirs = Hash.new { |h, k| h[k] = [] } # package name -> package dirs
pkgs.each { |e| dirs[e['name']] << e['path'] }
Dir.glob('projects/*/vendored/*').each do |d|
  next unless (m = File.basename(d).match(/\A(.+?)-(\d[\d.]*)\z/))
  dirs[m[1]] << d
end
dirs.each_value(&:uniq!)
edited = File.readlines(ARGV[0]).map { |l| l.chomp.sub('external-packages/', '') }.reject(&:empty?)
done = {}
edited.each do |rel|
  dirs.each do |name, ds|
    own = ds.select { |d| rel.start_with?(d + '/') }.max_by(&:size) or next
    inner = rel.delete_prefix(own + '/')
    head = `git show HEAD:external-packages/#{rel} 2>/dev/null`
    work = File.read(rel)
    (ds - [own]).each do |d|
      other = File.join(d, inner)
      next unless File.exist?(other)
      next if done[other]
      ohead = `git show HEAD:external-packages/#{other} 2>/dev/null`
      next unless ohead == head
      next if File.read(other) == work
      done[other] = rel
      puts "#{other} differs from #{rel}#{apply ? ' (copied)' : ''}"
      File.write(other, work) if apply
    end
  end
end
puts "#{done.size} copies out of step"
