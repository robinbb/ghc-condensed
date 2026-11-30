module Text.Blaze.Html.Renderer.Pretty
    ( renderHtml
    ) where

import Data.String (String)

import Text.Blaze.Html (Html)
import Text.Blaze.Renderer.Pretty (renderMarkup)

renderHtml :: Html -> String
renderHtml = renderMarkup
