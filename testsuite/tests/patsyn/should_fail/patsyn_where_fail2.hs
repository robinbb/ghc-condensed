{-# LANGUAGE PatternSynonyms #-}

module PatSynWhereFail2 where

import Prelude  -- prelude-imports: no dump; list the names by hand

pattern P x <- x:xs where
  Just x = [x]
