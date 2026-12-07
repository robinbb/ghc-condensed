{-# LANGUAGE TypeFamilies #-}

module T2767a where

import Control.Monad ((>>), (>>=))

import Control.Monad (Monad(return))

import Data.Kind (Type)
import Prelude (error)

main = return ()

-- eval' :: Solver solver => Tree solver a -> [(Label solver,Tree solver a)] -> solver [a]
eval' (NewVar f) wl = do v <- newvarSM
                         eval' (f v) wl
eval' Fail       wl = continue wl

-- continue :: Solver solver => [(Label solver,Tree solver a)] -> solver [a] 
continue ((past,t):wl) = do gotoSM past
                            eval' t wl
continue _ = error "continue: unexpected argument"
data Tree s a
                = Fail
                | NewVar (Term s -> Tree s a)

class Monad solver => Solver solver where
        type Term solver        :: Type
        type Label solver       :: Type
        newvarSM        :: solver (Term solver)
        gotoSM          :: Label solver -> solver ()
