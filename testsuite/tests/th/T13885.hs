{-# LANGUAGE GADTs #-}
{-# LANGUAGE TemplateHaskell #-}
{-# LANGUAGE TypeFamilies #-}
{-# LANGUAGE TypeOperators #-}
module Main where

import Control.Monad (fail, (>>=))

import Data.List (and, map, zipWith)
import Data.Function (($))
import Control.Monad (Monad(return))
import Data.Eq (Eq((/=)))
import System.IO (IO, print)
import Prelude (type (~))

import Data.Function (on)
import Language.Haskell.TH.Syntax

data a :~: b where
  Refl :: a ~ b => a :~: b

$(return [])

main :: IO ()
main = print
  $(do TyConI (DataD _ _ tycon_tyvars _
                     [ForallC con_tyvars _ _] _) <- reify ''(:~:)

       let tvbName :: TyVarBndr flag -> Name
           tvbName (PlainTV  n _)   = n
           tvbName (KindedTV n _ _) = n

       lift $ and $ zipWith (/=) (map tvbName tycon_tyvars) (map tvbName con_tyvars))
