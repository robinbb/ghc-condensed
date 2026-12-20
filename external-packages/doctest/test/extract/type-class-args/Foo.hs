module Foo where

import Data.Int (Int)
import Data.String (String)


class Foo a where

  bar :: a    -- ^ foo
      -> Int  -- ^ bar
      -> String
