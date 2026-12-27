# Run with ruby test/formula_test.rb. Only the declarations run during import.
class Formula
  %i[desc homepage url sha256 version license keg_only test].each do |directive|
    define_singleton_method(directive) { |*args| }
  end
end

paths = Dir[File.expand_path("../Formula/junie*.rb", __dir__)]
abort "No Junie formulae found" if paths.empty?

paths.each do |path|
  name = File.basename(path, ".rb").capitalize.sub("@", "AT").delete(".")
  # Isolate each import so a previous file cannot supply the expected class.
  namespace = Module.new
  namespace.module_eval(File.read(path), path)
  unless namespace.const_defined?(name, false) && namespace.const_get(name, false) < Formula
    abort "#{path}: expected class #{name} < Formula, found #{namespace.constants(false).inspect}"
  end
end
