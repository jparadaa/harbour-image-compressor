/*
 * Compresor de fotos usando hbgd
 */

REQUEST HB_CODEPAGE_ESWIN
REQUEST HB_CODEPAGE_UTF8
REQUEST HB_LANG_ES

PROCEDURE Main()
   LOCAL cFotoOriginal := "Cubeta bca15w-40_Premium_Blue_8600_ES_1.jpg"
   LOCAL cFotoComprimida := "Cubeta bca15w-40_Premium_Blue_8600_ES_1-OPTIMIZADO.jpg"

   hb_cdpSelect("UTF8")
   hb_LangSelect('ES')
   
   ? "=== Compresor de Fotos con hbgd ==="
   ? ""
   
   IF !File(cFotoOriginal)
      ? "✗ Error: No se encuentra " + cFotoOriginal
      WAIT
      RETURN
   ENDIF
   
   ? "Archivo original: " + cFotoOriginal
   ? "Tamaño original:  " + Transform(hb_vfSize(cFotoOriginal)/1024, "999,999.99") + " KB"
   ? ""
   
   IF ComprimirFoto(cFotoOriginal, cFotoComprimida, 1920, 1080, 85)
      ? ""
      ? "✓ Foto comprimida exitosamente!"
      ? "Archivo salida:   " + cFotoComprimida
      ? "Tamaño final:     " + Transform(hb_vfSize(cFotoComprimida)/1024, "999,999.99") + " KB"
      ? "Reducción:        " + Transform((1 - hb_vfSize(cFotoComprimida)/hb_vfSize(cFotoOriginal))*100, "999.9") + "%"
   ELSE
      ? "✗ Error al comprimir la foto"
   ENDIF
   
   ? ""
   WAIT "Presiona una tecla..."
RETURN

FUNCTION ComprimirFoto(cArchivoIn, cArchivoOut, nMaxAncho, nMaxAlto, nCalidad)
   LOCAL pImagenOriginal, pImagenRedimensionada
   LOCAL nAnchoOrig, nAltoOrig
   LOCAL nNuevoAncho, nNuevoAlto
   LOCAL nRatio
   LOCAL cExtension
   LOCAL nTamanoKB
   
   IF nMaxAncho == NIL; nMaxAncho := 1920; ENDIF
   IF nMaxAlto == NIL; nMaxAlto := 1080; ENDIF
   IF nCalidad == NIL; nCalidad := 85; ENDIF
   
   // Validar tamaño mínimo (100KB)
   nTamanoKB := hb_vfSize(cArchivoIn) / 1024
   
   IF nTamanoKB < 100
      ? "⚠ La imagen es muy pequeña (" + Transform(nTamanoKB, "999.99") + " KB)"
      ? "  No se comprimirá para evitar pérdida de calidad innecesaria"
      RETURN .F.
   ENDIF
   
   ? "Procesando imagen..."
   
   // Cargar imagen según formato
   cExtension := Lower(SubStr(cArchivoIn, RAt(".", cArchivoIn)))
   
   DO CASE
      CASE cExtension $ ".jpg.jpeg"
         pImagenOriginal := gdImageCreateFromJpeg(cArchivoIn)
         
      CASE cExtension == ".png"
         pImagenOriginal := gdImageCreateFromPng(cArchivoIn)
         
      CASE cExtension == ".gif"
         pImagenOriginal := gdImageCreateFromGif(cArchivoIn)
         
      OTHERWISE
         ? "✗ Formato no soportado: " + cExtension
         RETURN .F.
   ENDCASE
   
   IF pImagenOriginal == NIL
      ? "✗ Error al cargar la imagen"
      RETURN .F.
   ENDIF
   
   // Obtener dimensiones originales
   nAnchoOrig := gdImageSX(pImagenOriginal)
   nAltoOrig := gdImageSY(pImagenOriginal)
   
   ? "Dimensiones originales: " + AllTrim(Str(nAnchoOrig)) + " x " + AllTrim(Str(nAltoOrig)) + " px"
   
   // Calcular nuevas dimensiones
   IF nAnchoOrig > nMaxAncho .OR. nAltoOrig > nMaxAlto
      
      nRatio := Min(nMaxAncho / nAnchoOrig, nMaxAlto / nAltoOrig)
      
      nNuevoAncho := Int(nAnchoOrig * nRatio)
      nNuevoAlto := Int(nAltoOrig * nRatio)
      
      ? "Redimensionando a: " + AllTrim(Str(nNuevoAncho)) + " x " + AllTrim(Str(nNuevoAlto)) + " px"
      
      pImagenRedimensionada := gdImageCreateTrueColor(nNuevoAncho, nNuevoAlto)
      
      IF pImagenRedimensionada == NIL
         ? "✗ Error al crear imagen redimensionada"
         gdImageDestroy(pImagenOriginal)
         RETURN .F.
      ENDIF
      
      gdImageCopyResampled(pImagenRedimensionada, pImagenOriginal, ;
                          0, 0, 0, 0, ;
                          nNuevoAncho, nNuevoAlto, ;
                          nAnchoOrig, nAltoOrig)
      
      gdImageDestroy(pImagenOriginal)
      
   ELSE
      ? "La imagen ya es menor que el tamaño máximo"
      pImagenRedimensionada := pImagenOriginal
   ENDIF
   
   ? "Guardando con calidad " + AllTrim(Str(nCalidad)) + "%..."
   
   gdImageJpeg(pImagenRedimensionada, cArchivoOut, nCalidad)
   
   gdImageDestroy(pImagenRedimensionada)
   
   IF !File(cArchivoOut)
      ? "✗ Error: no se pudo guardar " + cArchivoOut
      RETURN .F.
   ENDIF
   
RETURN .T.