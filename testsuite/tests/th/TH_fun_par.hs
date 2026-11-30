{-# LANGUAGE TemplateHaskell #-}

module TH_fun_par where

import Control.Monad ((>>), (>>=))

import Data.List (length)
import Data.Maybe (Maybe(Just))
import Data.Bool (Bool(False, True))
import Data.Function (const, ($), (.))
import Control.Monad (Monad(return))
import Data.Int (Int)
import Prelude (Num((+)), even)

import Data.Foldable (for_)
import System.IO
import Language.Haskell.TH

do let eLam = [e| \a b -> (b,a) |]
       eOp  = [e| even . length |]
   e1 <- [e| const @Int @Bool (1 + 2) True |]
   e2 <- [e| $eLam (Just 'x') False |]
   e3 <- [e| $eOp "Hello" |]
   for_ [e1, e2, e3] $ \e -> do
     runIO $ hPutStrLn stderr $ pprint e
   return []
