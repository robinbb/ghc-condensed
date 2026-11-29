{-# LANGUAGE TemplateHaskell #-}
module T2685a (th) where

import Prelude (undefined)

import Language.Haskell.TH

newtype NT = C (() -> ())

th :: Q [Dec]
th = [d| foo = C undefined |]
