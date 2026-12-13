{-# OPTIONS -XTemplateHaskell #-} 
module TH( x , T(..)) where 
import Control.Monad (Monad(return))
import Data.Int (Int)
import Language.Haskell.TH

data T f = MkT (f Int)

x = $(return (SigE (VarE 'x) (AppT (ConT ''T) (AppT ArrowT (ConT ''Int)))))
 



