{-# LANGUAGE PatternSynonyms #-}

module T25900 ( pattern Just
              , pattern Left
              , pattern (:|)
              ) where

import Prelude

import Data.List.NonEmpty (pattern (:|))
