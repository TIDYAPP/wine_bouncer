# typed: strong

# These modules only ever extend Grape's objects, which have the methods of Kernel. Including it in lib/ would put
# Kernel in front of Grape's own methods.
module WineBouncer::AuthMethods
  include Kernel
end

module WineBouncer::Extension
  include Kernel
end

# The app's own model, for the initializer template.
class User
  sig { params(id: T.nilable(T.any(Integer, String))).returns(User) }
  def self.find(id); end
end
