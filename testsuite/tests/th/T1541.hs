{-# LANGUAGE TemplateHaskell #-}
module T1541 where

import Data.Bool (Bool)
import Data.Int (Int)
import Prelude (error)

$( [d|  infixr 3 +++
        (+++) :: Int -> Bool -> Bool
        (+++) x y = error "ruk"
   |])

-- This definition will only typecheck if the
-- the fixity of (+++) is infixr
foo p q r = p +++ q +++ r
