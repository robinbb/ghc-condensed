{-# LANGUAGE PatternSynonyms #-}

module PatSynWhereFail4 where

import Prelude  -- prelude-imports: no dump; list the names by hand

pattern P x <- x:xs where
  P x = wrap x
  wrap x = [x]
