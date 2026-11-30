{-# LANGUAGE TypeData #-}

module Bug25739 (Bar) where

import GHC.Records (getField)

import Prelude

type data Foo = Bar
