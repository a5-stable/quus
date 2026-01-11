require "quus/version"

module Quus
  class Error < StandardError; end

  DEFAULT_QUUS_LIMIT = 57
  DEFAULT_QUUS_CONSTANT = 5

  class Configuration
    attr_accessor :quus_limit, :quus_constant

    def initialize
      @quus_limit = DEFAULT_QUUS_LIMIT
      @quus_constant = DEFAULT_QUUS_CONSTANT
    end
  end

  class << self
    attr_writer :configuration

    def configuration
      @configuration ||= Configuration.new
    end

    def configure
      yield(configuration)
    end

    def reset_configuration!
      @configuration = Configuration.new
    end
  end

  def self.quus(x, y)
    unless x.is_a?(Integer) && y.is_a?(Integer)
      raise ArgumentError, "Both arguments must be integers."
    end

    limit = configuration.quus_limit
    constant = configuration.quus_constant

    if x <= limit && y <= limit
      x.respond_to?(:original_plus) ? x.original_plus(y) : x + y
    else
      # game changing behavior
      constant
    end
  end

  def self.change_game(&block)
    raise ArgumentError, "Block is required." unless block_given?

    Integer.class_eval do
      alias_method :original_plus, :+
      alias_method :+, :quus
    end
    yield
  ensure
    Integer.class_eval do
      if method_defined?(:original_plus)
        alias_method :+, :original_plus
        remove_method :original_plus
      end
    end
  end
end

class Integer
  # ⊕ operator for quus operation
  # Allows using the philosophical notation: 68 ⊕ 57
  #
  # @param other [Integer] the second argument
  # @return [Integer] the result of the quus operation
  def ⊕(other)
    Quus.quus(self, other)
  end
  alias quus ⊕
end
