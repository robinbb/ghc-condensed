module Good (Good(..)) where

import Prelude

class Good a where
  isGood :: a -> Bool
