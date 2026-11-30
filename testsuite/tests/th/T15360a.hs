{-# LANGUAGE TemplateHaskell #-}
module T15360a where

import Prelude (fromInteger, fromRational)

import Data.Maybe (Maybe(Just))
import Data.Bool (Bool(True))
import Data.Function (($))
import Control.Monad (Monad(return))
import Data.Int (Int)
import Prelude (Double)

import Language.Haskell.TH

data T a b c = Mk a b c

bar :: $( return $ AppT (InfixT (ConT ''Int) ''T (ConT ''Bool)) (ConT ''Double) )
bar = Mk 5 True 3.14

baz :: $( return $ AppT (ParensT (ConT ''Maybe)) (ConT ''Int) )
baz = Just 5
