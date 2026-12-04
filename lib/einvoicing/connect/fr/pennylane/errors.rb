# frozen_string_literal: true

module Einvoicing
  module Connect
    module FR
      module Pennylane
        Error           = Class.new(StandardError) unless defined?(Error)
        AuthError       = Class.new(Error) unless defined?(AuthError)
        OAuthError      = Class.new(Error) unless defined?(OAuthError)
        SubmissionError = Class.new(Error) unless defined?(SubmissionError)
        # Asked of this module alone: `defined?` would also find a top-level
        # ::TimeoutError an application or another gem defines, and this one
        # would then never exist under Pennylane::Error.
        TimeoutError    = Class.new(Error) unless const_defined?(:TimeoutError, false)
      end
    end
  end
end
