{-# OPTIONS_GHC -fwarn-orphans #-}
module T4912 where

import Data.Function (id)

import T4912a


type OurData = TheirData

instance Foo TheirData where
     foo = id

instance Bar OurData where
     bar _ = "Ours"
