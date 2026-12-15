module Web.Authenticate.Internal
    ( AuthenticateException (..)
    ) where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Control.Exception (Exception)

data AuthenticateException =
      RpxnowException String
    | NormalizationException String
    | DiscoveryException String
    | AuthenticationException String
  deriving (Show)
instance Exception AuthenticateException
