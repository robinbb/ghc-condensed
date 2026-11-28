{-# LANGUAGE TemplateHaskell #-}
module B where

import A
import Language.Haskell.TH.Syntax (Lift(..))

main = print $(lift (A.foo 41))
