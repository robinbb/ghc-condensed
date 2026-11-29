{-# LANGUAGE TemplateHaskell #-}
module ThDataDeclContext where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Language.Haskell.TH

-- A data declaration built by Template Haskell may not carry a context
-- any more than one written in source may.
$(do let a = mkName "a"
     pure [DataD [AppT (ConT ''Eq) (VarT a)] (mkName "T") [PlainTV a BndrReq] Nothing
             [NormalC (mkName "MkT") [(Bang NoSourceUnpackedness NoSourceStrictness, VarT a)]] []])
