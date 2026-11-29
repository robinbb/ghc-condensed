{-# LANGUAGE LinearTypes #-}
{-# LANGUAGE UnicodeSyntax #-}
module Linear8 where

import Data.Bool (Bool(False, True))
import Data.Int (Int)

correctLCase :: Int ⊸ Bool -> Int
correctLCase n = \case
  True -> n
  False -> n
