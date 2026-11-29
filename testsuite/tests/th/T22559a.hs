{-# LANGUAGE GADTs #-}
{-# LANGUAGE TemplateHaskell #-}
module T22559a where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Language.Haskell.TH

$(pure [NewtypeD
         [] (mkName "D") [] (Just StarT)
         (NormalC (mkName "MkD")
                  [( Bang NoSourceUnpackedness NoSourceStrictness
                   , ConT ''Int
                   )])
         []])
