{-# LANGUAGE TemplateHaskell #-}

module Bug where

import Control.Monad (return, (>>=), (>>))

import Prelude ( Monad(..), Bool(..), print, ($), fromInteger )
import Language.Haskell.TH.Syntax

$( do _stuff <- [| if True then 10 else 15 |]
      return [] )

$$( do _stuff <- [|| if True then 10 else 15 ||]
       return [] )
