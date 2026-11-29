{-# LANGUAGE PatternSynonyms #-}

module PatSynWhereFail1 where

import Prelude  -- prelude-imports: no dump; list the names by hand

pattern P x <- x:xs where
  P { head = x } = [x]
