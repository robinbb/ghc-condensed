{-# LANGUAGE TypeFamilies, GeneralizedNewtypeDeriving #-}

module T1496 where

import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)

import Data.Function (id)
import Data.Int (Int)
import System.IO (print)
import Prelude (Double)

import Data.Kind (Type)

data family Z :: Type -> Type

newtype instance Z Int = ZI Double
newtype instance Z Moo = ZM (Int,Int)

newtype Moo = Moo Int deriving(IsInt)
class IsInt t where
    isInt :: c Int -> c t

instance IsInt Int where isInt = id

main = case isInt (ZI 4.0) of ZM tu -> print tu