{-# LANGUAGE TemplateHaskell #-}

module T25196_aux where

import Data.List (replicate)
import Control.Monad (Monad((>>=)))
import Data.Int (Int)

import Language.Haskell.TH
import Language.Haskell.TH.Syntax
import Language.Haskell.TH.Lib

gen :: Int -> Q Exp
gen n = lamE (replicate n (newName "x" >>= varP)) [| () |]
