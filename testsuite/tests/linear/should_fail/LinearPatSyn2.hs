{-# LANGUAGE PatternSynonyms, LinearTypes #-}
module LinearPatSyn2 where

import Prelude  -- prelude-imports: no dump; list the names by hand

-- Should be rejected, #18806
pattern J :: x %1 -> Maybe x
pattern J a = Just a
