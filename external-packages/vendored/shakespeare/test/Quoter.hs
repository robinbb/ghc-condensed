{-# LANGUAGE CPP #-}
module Quoter (quote, quoteFile, quoteFileReload) where

import System.IO (FilePath)

import Language.Haskell.TH.Syntax
import Language.Haskell.TH.Quote (QuasiQuoter (..))

#ifdef TEST_COFFEE
import Prelude (error)
import Text.Coffee
import Text.Coffee (coffeeSettings)
import Text.Shakespeare (shakespeare)
#else
#  ifdef TEST_ROY
import Text.Roy
#  else
import Text.Julius
#  endif
#endif

quote :: QuasiQuoter
quoteFile :: FilePath -> Q Exp
quoteFileReload :: FilePath -> Q Exp
#ifdef TEST_COFFEE
translate ('#':'{':rest) = translate $ '%':'{':translate rest
translate (c:other) = c:translate other
translate [] = []

quote = QuasiQuoter { quoteExp = \s -> do
    rs <- coffeeSettings
    quoteExp (shakespeare rs) (translate s)
    , quotePat = error "quote: not a pattern quoter"
    , quoteType = error "quote: not a type quoter"
    , quoteDec = error "quote: not a declaration quoter"
    }

quoteFile = coffeeFile
quoteFileReload = coffeeFileReload
#else
#  ifdef TEST_ROY
quote = roy
quoteFile = royFile
quoteFileReload = royFileReload
#  else
quote = julius
quoteFile = juliusFile
quoteFileReload = juliusFileReload
#  endif
#endif
