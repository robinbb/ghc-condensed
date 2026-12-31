{-# LANGUAGE PatternSynonyms #-}

module T9023 where

import Prelude

pattern P a b = Just (a, b)
foo P{} = True
foo _ = error "foo: unexpected argument"
