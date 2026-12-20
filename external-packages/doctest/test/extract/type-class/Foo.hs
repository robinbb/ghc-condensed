module Foo where

import Data.String (String)


class ToString a where

  -- | Convert given value to a string.
  toString :: a -> String
