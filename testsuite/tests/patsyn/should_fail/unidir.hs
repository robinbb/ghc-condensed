{-# LANGUAGE PatternSynonyms #-}
module ShouldFail where

import Prelude  -- prelude-imports: no dump; list the names by hand

pattern Head x = x:_
