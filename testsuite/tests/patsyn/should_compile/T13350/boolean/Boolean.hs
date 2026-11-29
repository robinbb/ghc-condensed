{-# LANGUAGE PatternSynonyms #-}
module Boolean (Boolean, data F, data T) where

import Prelude  -- prelude-imports: no dump; list the names by hand

newtype Boolean = Boolean Int

pattern F, T :: Boolean
pattern F = Boolean 0
pattern T = Boolean 1
{-# COMPLETE F, T #-}
