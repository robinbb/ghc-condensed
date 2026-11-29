{-# LANGUAGE PatternSynonyms #-}
module ShouldFail where

import Prelude  -- prelude-imports: no dump; list the names by hand

varWithLocalPatSyn x = case x of
    P -> ()
  where
    pattern P = ()
