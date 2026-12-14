{-# OPTIONS_GHC -Wno-redundant-constraints #-}
{-# LANGUAGE ConstraintKinds, TemplateHaskell, TypeFamilies #-}

module T7021a where

import Control.Monad (fail, (>>=))

import Data.Maybe (Maybe(Just))
import Text.Read (Read)
import Text.Show (Show)
import Prelude (Num, undefined)

import GHC.Exts
import Language.Haskell.TH

type IOable a = (Show a, Read a)
type family ALittleSilly :: Constraint

data Proxy a = Proxy

foo :: IOable a => a
foo = undefined

baz :: a b => Proxy a -> b
baz = undefined

bar :: ALittleSilly  => a
bar = undefined

test :: Q Exp
test = do
    Just fooName <- lookupValueName "foo"
    Just bazName <- lookupValueName "baz"
    Just barName <- lookupValueName "bar"
    _ <- reify fooName
    _ <- reify bazName
    _ <- reify barName
    _ <- [t| forall a. (Show a, (Read a, Num a)) => a -> a |]
    [| \_ -> 0 |]
