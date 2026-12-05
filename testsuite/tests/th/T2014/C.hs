{-# LANGUAGE TemplateHaskell #-}
module C where

import Prelude (undefined)

import B

foo :: a
foo = undefined
  where _second = $( expQ )
