{-# LANGUAGE TemplateHaskell #-}

module T8987 where
import Prelude  -- prelude-imports: no dump; list the names by hand
import Language.Haskell.TH

$(reportWarning ['1', undefined] >> return [])