module ShouldSucceed where

import Data.List ((++))
import Data.Char (Char)

type AnnExpr a = (a,Expr a)

data Expr a = Var [Char]
              | App (AnnExpr a) (AnnExpr a)

g (_,(Var name)) = [name]
g (_,(App e1 e2)) = (g e1) ++ (g e2)
