{-# LANGUAGE PatternSynonyms #-}

module T9023 where

import Data.Maybe (Maybe(Just))
import Data.Bool (Bool(True))
import Prelude (error)

pattern P a b = Just (a, b)
foo P{} = True
foo _ = error "foo: unexpected argument"
