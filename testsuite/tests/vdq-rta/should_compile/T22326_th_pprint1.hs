{-# LANGUAGE RequiredTypeArguments #-}
{-# LANGUAGE TemplateHaskell #-}

module T22326_th_pprint1 where

import Prelude

import System.IO
import Language.Haskell.TH

do decls <-
     [d|
         -- Definition:
         f :: Integer -> forall a -> Num a => a
         f m (type _) = fromInteger m

         -- Usage:
         x = 42 `f` (type Double)
         n = f 42 (type Integer)
       |]
   runIO $ hPutStrLn stderr $ pprint decls
   return []
