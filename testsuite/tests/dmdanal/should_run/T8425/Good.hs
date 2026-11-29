module Good (Good(..)) where

import Data.Bool (Bool)

class Good a where
  isGood :: a -> Bool
