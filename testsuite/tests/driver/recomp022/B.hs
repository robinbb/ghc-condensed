{-# LANGUAGE TemplateHaskell #-}
module B where

import Prelude  -- prelude-imports: no dump; list the names by hand

import A
import Language.Haskell.TH.Syntax (Lift(..))

main = print $(lift (A.foo 41))
