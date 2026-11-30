{-# LANGUAGE Haskell2010 #-}
{-# LANGUAGE GADTs #-}
{-# LANGUAGE TemplateHaskell #-}
module T11721_TH where


import Control.Monad ((>>=))

import Data.Bool (Bool(False), (&&))
import Control.Monad (Monad(return), MonadFail(fail))
import Data.Eq (Eq((==)))
import System.IO (IO, print)

import qualified Data.Kind as K
import Language.Haskell.TH

data T (a :: K.Type) where
  MkT :: forall b a. b -> T a

$(return [])

main :: IO ()
main = print
  $(do let rightOrder :: [TyVarBndr flag] -> Bool
           rightOrder [KindedTV b _ _, KindedTV a _ _]
             = nameBase b == "b" && nameBase a == "a"
           rightOrder _ = False

       TyConI (DataD _ _ _ _
                     [ForallC con_tvbs1 _ _] _) <- reify ''T
       DataConI _ (ForallT con_tvbs2 _ _) _ <- reify 'MkT

       if rightOrder con_tvbs1 && rightOrder con_tvbs2
          then [| () |]
          else fail "T11721_TH failed")
