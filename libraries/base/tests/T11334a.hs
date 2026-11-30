{-# LANGUAGE Haskell2010 #-}
module Main (main) where

import Control.Monad ((>>))

import Data.Maybe (Maybe(Just))
import System.IO (print)

import Data.Typeable
import GHC.Types

main :: IO ()
main = do
  print (typeOf (Proxy :: Proxy ('Just :: Type -> Maybe Type)))
  print (typeOf (Proxy :: Proxy (TYPE ('BoxedRep 'Lifted))))
  print (typeOf (Proxy :: Proxy (TYPE ('BoxedRep 'Unlifted))))
