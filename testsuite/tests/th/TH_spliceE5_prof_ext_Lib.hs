module TH_spliceE5_prof_ext_Lib where

import Data.List (concat, map)
import Control.Monad (Monad(return))
import Data.String (String)

import Language.Haskell.TH

expandVars :: [String] -> Q Exp
expandVars s = [| concat $(return (ListE (map f s))) |]
  where
    f x = VarE (mkName x)
