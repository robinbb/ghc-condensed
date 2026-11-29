{-# LANGUAGE PatternSynonyms #-}
module T12488c ( T (pattern A) ) where

import Prelude  -- prelude-imports: no dump; list the names by hand

data T = A