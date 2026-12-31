{-# OPTIONS_GHC -O1 #-}
-- #2018

module Bug1 where

 import Prelude

 data A a where
   MkA :: A ()

 class C w where
   f :: forall a . w a -> Maybe a

 instance C A where
   f MkA  = Just ()
