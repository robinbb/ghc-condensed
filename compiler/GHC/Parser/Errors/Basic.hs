module GHC.Parser.Errors.Basic where

import GHC.Utils.Outputable ( SDoc, text )

-- | The operator occurrence in the 'PsErrOperatorWhitespaceExtConflict'
-- diagnostic: a spelling that some extension reads as syntax.
data OperatorWhitespaceSymbol
   = OperatorWhitespaceSymbol_PrefixPercent
   | OperatorWhitespaceSymbol_PrefixDollar
   | OperatorWhitespaceSymbol_PrefixDollarDollar
   | OperatorWhitespaceSymbol_PrefixDot       -- ^ @(.x)@, a selector under OverloadedRecordDot
   | OperatorWhitespaceSymbol_TightInfixDot   -- ^ @r.x@, a projection under OverloadedRecordDot

pprOperatorWhitespaceSymbol :: OperatorWhitespaceSymbol -> SDoc
pprOperatorWhitespaceSymbol = \case
  OperatorWhitespaceSymbol_PrefixPercent      -> text "%"
  OperatorWhitespaceSymbol_PrefixDollar       -> text "$"
  OperatorWhitespaceSymbol_PrefixDollarDollar -> text "$$"
  OperatorWhitespaceSymbol_PrefixDot          -> text "."
  OperatorWhitespaceSymbol_TightInfixDot      -> text "."

-- | The operator occurrence type in the 'PsOperatorWhitespaceMessage' diagnostic.
data OperatorWhitespaceOccurrence
   = OperatorWhitespaceOccurrence_Prefix
   | OperatorWhitespaceOccurrence_Suffix
   | OperatorWhitespaceOccurrence_TightInfix
