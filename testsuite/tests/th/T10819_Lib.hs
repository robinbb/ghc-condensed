module T10819_Lib where

import Data.Maybe (Maybe(Nothing))
import Control.Monad (Monad(return))

import Language.Haskell.TH.Syntax

doSomeTH s tp drv = return [NewtypeD [] n [] Nothing (NormalC n
    [(Bang NoSourceUnpackedness NoSourceStrictness, ConT tp)]) drv]
  where n = mkName s
