{-# LANGUAGE PatternSynonyms #-}

module T9023 where

import Data.Maybe (Maybe(Just))
import Data.Bool (Bool(True))

pattern P a b = Just (a, b)
foo P{} = True
