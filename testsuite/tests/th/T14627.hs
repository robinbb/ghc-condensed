{-# LANGUAGE TemplateHaskell #-}
import Prelude  -- prelude-imports: no dump; list the names by hand
import Language.Haskell.TH.Syntax

[d| f = Bool |] >>= addTopDecls >> return []

main = return ()
