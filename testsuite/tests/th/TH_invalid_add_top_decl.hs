{-# LANGUAGE TemplateHaskell #-}
import Prelude  -- prelude-imports: no dump; list the names by hand
import Language.Haskell.TH
import Language.Haskell.TH.Syntax

$(do
  invalidDecl <- valD (varP (mkName "emptyDo")) (normalB (doE [])) []
  addTopDecls [invalidDecl]
  return [])
