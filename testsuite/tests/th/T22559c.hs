{-# LANGUAGE GADTs #-}
{-# LANGUAGE TemplateHaskell #-}
{-# LANGUAGE TypeFamilies #-}
module T22559c where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Language.Haskell.TH

data family D

$(pure [NewtypeInstD
         [] Nothing
         (ConT (mkName "D")) (Just StarT)
         (NormalC (mkName "MkD")
                  [( Bang NoSourceUnpackedness NoSourceStrictness
                   , ConT ''Int
                   )])
         []])
