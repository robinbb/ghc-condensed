{-# LANGUAGE CPP #-}
-- | Hledger-related functions that use CPP macros for multiple
module Hledger.StockQuotes.Compat
    ( allJournalCommodities
    ) where

import Data.Semigroup (Semigroup((<>)))

import Hledger (CommoditySymbol, Journal (..))

import qualified Data.Map.Strict as M

-- | Get all declared & inferred commodities of a Journal.
allJournalCommodities :: Journal -> [CommoditySymbol]
allJournalCommodities journal =
-- TODO: remove < 1.41 support after we drop GHC 9.8
    M.keys (jdeclaredcommodities journal)
        <> M.keys (jinferredcommoditystyles journal)
