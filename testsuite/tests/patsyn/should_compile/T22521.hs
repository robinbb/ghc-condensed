{-# LANGUAGE PatternSynonyms #-}
{-# LANGUAGE ViewPatterns #-}
module Bug (data P) where

import Data.Bool (Bool(True))

pattern P :: C a => a
pattern P <- (m -> True)

class C a where
  m :: a -> Bool
