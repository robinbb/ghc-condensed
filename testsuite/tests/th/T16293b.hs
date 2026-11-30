{-# LANGUAGE MagicHash #-}
{-# LANGUAGE TemplateHaskell #-}
module T16293b where

import Prelude (fromInteger)

import Data.List ((++))
import Data.Function (($))
import Data.Eq (Eq((==)))
import Text.Show (Show(show))

import Control.Monad
import GHC.Exts
import Language.Haskell.TH

f :: ()
f = $(do PrimTyConI _ arity _ <- reify ''Proxy#
         unless (arity == 1) $
           fail $ "Unexpected arity for Proxy#: " ++ show arity
         [| () |])
