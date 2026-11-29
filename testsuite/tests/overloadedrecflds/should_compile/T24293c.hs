{-# LANGUAGE TemplateHaskell #-}
module T24293c where
import Prelude  -- prelude-imports: no dump; list the names by hand
import Language.Haskell.TH

data Cheval = Cheval { hibou :: Int }
data Agneau = Agneau { hibou :: Bool }

name = $(do
  n <- lookupValueName "hibou"
  pure $ LitE $ StringL $ show n)
