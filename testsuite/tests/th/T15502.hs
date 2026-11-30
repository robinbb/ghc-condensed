{-# LANGUAGE TemplateHaskell #-}

module T15502 where

import Prelude (fromInteger)

import Data.Bounded (Bounded(maxBound, minBound))
import Data.Int (Int)
import System.IO (print)
import Prelude (Integral(toInteger), Num((+)))

import Language.Haskell.TH.Syntax  (Lift(lift))

main = print ( $( lift (toInteger (maxBound :: Int) + 1) )
             , $( lift (minBound :: Int) )
             )
