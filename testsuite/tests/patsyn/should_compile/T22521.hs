{-# LANGUAGE PatternSynonyms #-}
{-# LANGUAGE ViewPatterns #-}
module Bug (data P) where

import Prelude

pattern P :: C a => a
pattern P <- (m -> True)

class C a where
  m :: a -> Bool
