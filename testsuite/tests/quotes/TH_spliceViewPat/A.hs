{-# LANGUAGE ViewPatterns #-}
module A where

import Data.Function (($), (.))
import Prelude (Num((*)), error)

import Language.Haskell.TH.Quote
import Language.Haskell.TH

foo :: QuasiQuoter
foo = QuasiQuoter { quotePat = \s -> viewP [|(*2)|] (varP . mkName $ s)
                  , quoteExp = error "foo: not an expression quoter"
                  , quoteType = error "foo: not a type quoter"
                  , quoteDec = error "foo: not a declaration quoter" }

bar :: QuasiQuoter
bar = QuasiQuoter { quotePat = \_ -> [p|((*3) -> fixed_var)|]
                  , quoteExp = error "bar: not an expression quoter"
                  , quoteType = error "bar: not a type quoter"
                  , quoteDec = error "bar: not a declaration quoter" }
