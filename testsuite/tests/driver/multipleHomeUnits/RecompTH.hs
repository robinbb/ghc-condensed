{-# LANGUAGE TemplateHaskell #-}
module RecompTH where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Dep

qux = $(const [| () |] foo)
