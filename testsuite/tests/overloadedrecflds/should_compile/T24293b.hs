{-# LANGUAGE TemplateHaskell #-}
{-# LANGUAGE NoFieldSelectors #-}
module T24293b where
import Control.Monad ((>>=))
import Data.Bool (Bool(False))
import Data.Function (($))
import Control.Applicative (Applicative(pure))
import Data.Int (Int)
import Text.Show (Show(show))
import Language.Haskell.TH

data Cheval = Cheval { hibou :: Int }

hibou :: Bool
hibou = False

name = $(do
  n <- lookupValueName "hibou"
  pure $ LitE $ StringL $ show n)
