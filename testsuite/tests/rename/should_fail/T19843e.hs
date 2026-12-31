{-# LANGUAGE PatternSynonyms #-}

module T19843e where

import Prelude

pattern Mup k = Just k

foo (Map _) = undefined
