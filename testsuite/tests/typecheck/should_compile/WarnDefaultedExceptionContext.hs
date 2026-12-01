module WarnDefaultedExceptionContext where

import Prelude (userError)

import Control.Exception

-- The implicit ExceptionContext constraint here should be defaulted with a warning
exc :: SomeException
exc = SomeException (userError "uh oh")

