{-# LANGUAGE ExistentialQuantification #-}
{-# LANGUAGE TemplateHaskell #-}
module T13782 where

import Control.Monad (fail, (>>=))
import Prelude (fromInteger)

import Data.Maybe (Maybe)
import Control.Monad (Monad(return), mapM)
import Data.Int (Int)

import Language.Haskell.TH

$(do TyConI (DataD _ _ [KindedTV a1 _ _] _ _ _) <- reify ''Maybe
     [f,a2] <- mapM newName ["f","a"]
     return [ SigD f (ForallT [PlainTV a1 SpecifiedSpec,
                               KindedTV a2 SpecifiedSpec (AppT (ConT ''Maybe) (VarT a1))]
                   [] (ConT ''Int))
            , ValD (VarP f) (NormalB (LitE (IntegerL 42))) []
            ])
