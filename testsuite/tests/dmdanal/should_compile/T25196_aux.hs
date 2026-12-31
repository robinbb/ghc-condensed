{-# LANGUAGE TemplateHaskell #-}

module T25196_aux where

import Prelude

import Language.Haskell.TH

gen :: Int -> Q Exp
gen n = lamE (replicate n wildP) [| () |]
