{-# LANGUAGE PatternSynonyms #-}
module Mod where

import Prelude  -- prelude-imports: no dump; list the names by hand

data T = C

pattern D = C

{-# COMPLETE D :: T #-}
