{-# LANGUAGE PatternSynonyms, ViewPatterns #-}
module Boolean (Boolean, data F, data T) where

import Prelude  -- prelude-imports: no dump; list the names by hand

newtype Boolean = Boolean Int

-- F and T are opaque (views that can fail): the checker would see through
-- synonyms of literals and call the pragma false, while the package keeps
-- the constructor to itself and builds no other Boolean
pattern F, T :: Boolean
pattern F <- (isF -> True) where F = Boolean 0
pattern T <- (isT -> True) where T = Boolean 1

isF, isT :: Boolean -> Bool
isF (Boolean n) = n == 0
isT (Boolean n) = n == 1
{-# COMPLETE F, T #-}
