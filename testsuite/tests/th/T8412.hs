{-# LANGUAGE TemplateHaskell #-}

import Prelude  -- prelude-imports: no dump; list the names by hand
import Language.Haskell.TH

type T = $(return $ LitT $ NumTyLit (-1))
