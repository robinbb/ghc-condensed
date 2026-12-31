{-# LANGUAGE TemplateHaskell #-}
module C where

import Prelude

import B

foo :: a
foo = undefined
  where _second = $( expQ )
