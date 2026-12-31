{-# LANGUAGE ViewPatterns #-}

module T19843b where

import Prelude

foo (Map even -> _) = undefined
