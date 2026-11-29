module Lib where

import Prelude  -- prelude-imports: no dump; list the names by hand

foreign import ccall "foo" foo :: Int

bar = foo
