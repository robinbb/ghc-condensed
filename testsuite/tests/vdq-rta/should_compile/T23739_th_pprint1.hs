{-# LANGUAGE RequiredTypeArguments #-}
{-# LANGUAGE TemplateHaskell #-}

module T23739_th_pprint1 where

import Control.Monad ((>>), (>>=))

import Data.Function (($))
import Control.Monad (Monad(return))
import Prelude (Integer, Num(fromInteger))

import System.IO
import Language.Haskell.TH

do decls <-
     [d|
         f :: Integer -> forall a -> Num a => a
         f n t = fromInteger @t n
       |]
   runIO $ hPutStrLn stderr $ pprint decls
   return []
