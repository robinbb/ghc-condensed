module T7445a ( foo ) where

import Prelude (fromInteger)

import Data.Maybe (Maybe(Nothing))
import Data.Function (const)
import Text.Show (Show)
import Prelude (Integer)

import Data.Data
import Language.Haskell.TH.Quote
import Language.Haskell.TH

data Expr
    =  IntExpr Integer
    deriving (Show, Typeable, Data)

foo :: ExpQ
foo = dataToExpQ (const Nothing) (IntExpr 1)
