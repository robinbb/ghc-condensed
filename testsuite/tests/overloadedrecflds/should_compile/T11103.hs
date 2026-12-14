{-# LANGUAGE TemplateHaskell #-}

module T11103 where

import Control.Monad ((>>=))

import Control.Monad (Monad(return))
import Data.Int (Int)
import Prelude (error)

import Language.Haskell.TH

data R = MkR { foo :: Int, bar :: Int }
data S = MkS { foo :: Int }

$(do info <- reify ''R
     case info of
       TyConI (DataD _ _ _ _ [RecC _ [(foo_n, _, _), (bar_n, _, _)]] _)
         -> do { _ <- reify bar_n -- This is unambiguous
               ; _ <- reify foo_n -- This is ambiguous
               ; return []
               }
       _ -> error "unexpected result of reify")
