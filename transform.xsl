<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet version="1.0" 
    xmlns:xsl="http://www.w3.org/1999/XSL/Transform" 
    xmlns:tei="http://www.tei-c.org/ns/1.0" 
    xmlns="http://www.w3.org/1999/xhtml">

    <xsl:output method="html" encoding="UTF-8" indent="yes"/>

    <xsl:key name="temi" match="tei:term" use="@xml:id"/>

    <xsl:template match="/">
        <html>
            <head>
                <title><xsl:value-of select="//tei:titleStmt/tei:title"/></title>
                <link rel="preconnect" href="https://fonts.googleapis.com"/>
                <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin="anonymous"/>
                <link href="https://fonts.googleapis.com/css2?family=Libre+Baskerville&amp;family=Playfair+Display:ital,wght@0,700;1,400&amp;display=swap" rel="stylesheet"/>
                <link rel="stylesheet" type="text/css" href="style.css"/>
            </head>
            <body>
                <header>
                    <h1><xsl:value-of select="//tei:titleStmt/tei:title"/></h1>
                    <p>Progetto a cura di: <xsl:value-of select="//tei:respStmt/tei:name"/></p>
                    <button id="open-info-btn" onclick="openModal()">ℹ Info Progetto</button>
                </header>

                <div id="sticky-tools">
                    <h3>Evidenzia Elementi:</h3>
                    <div class="button-group">
                        <button class="btn-person" onclick="highlight('person', '#ffeb3b', this)">Persone</button>
                        <button class="btn-place" onclick="highlight('place', '#81c784', this)">Luoghi</button>
                        <button class="btn-org" onclick="highlight('org', '#4fc3f7', this)">Enti</button>
                        <button class="btn-bibl" onclick="highlight('bibl', '#e1bee7', this)">Opere</button>
                        <button class="btn-date" onclick="highlight('date', '#ffcc80', this)">Date</button>
                        <button class="btn-event" onclick="highlight('event', '#b0bec5', this)">Eventi</button>
                        
                        <button class="btn-theme" onclick="highlight('theme', '#f06292', this)">Temi</button>
                        
                        <button class="btn-reset" onclick="resetHighlights()">Reset ↺</button>
                    </div>
                </div>
                
                <div id="container">
                    <div id="facsimile-column">
                        <xsl:for-each select="//tei:surface">
                            <div class="page-image-container">
                                <xsl:attribute name="id"><xsl:value-of select="@xml:id"/></xsl:attribute>
                                <img class="facsimile-image">
                                    <xsl:attribute name="src"><xsl:value-of select="tei:graphic/@url"/></xsl:attribute>
                                </img>
                                <xsl:for-each select="tei:zone">
                                    <div class="zone">
                                        <xsl:attribute name="id"><xsl:value-of select="@xml:id"/></xsl:attribute>
                                        <xsl:attribute name="style">
                                            left: <xsl:value-of select="@ulx"/>px;
                                            top: <xsl:value-of select="@uly"/>px;
                                            width: <xsl:value-of select="@lrx - @ulx"/>px;
                                            height: <xsl:value-of select="@lry - @uly"/>px;
                                        </xsl:attribute>
                                    </div>
                                </xsl:for-each>
                            </div>
                        </xsl:for-each>
                    </div>

                    <div id="text-column">
                        <h2>Testo Trascritto</h2>
                        <xsl:apply-templates select="//tei:text/tei:body"/>
                        
                        <div id="indices">
                            <hr/>
                            <h3>Indici e Liste</h3>
                            <xsl:apply-templates select="//tei:back"/>
                        </div>
                    </div>
                </div>
            
                <div id="floating-buttons">
                    <button onclick="scrollToTop()" title="Torna in alto">⬆</button>
                    <button onclick="scrollToBottom()" title="Vai in fondo">⬇</button>
                </div>

                <div id="infoModal" class="modal">
                    <div class="modal-content">
                        <span class="close-btn" onclick="closeModal()">×</span>
                        <h2>Informazioni sul Progetto</h2>
                        
                        <div class="modal-section">
                            <h3>1. Pubblicazione Digitale</h3>
                            <p><strong>Titolo:</strong> <xsl:value-of select="//tei:titleStmt/tei:title"/></p>
                            <p><strong>Curatore:</strong> <xsl:value-of select="//tei:respStmt/tei:name"/></p>
                            <p><strong>Editore:</strong> <xsl:value-of select="//tei:publicationStmt/tei:publisher"/>, <xsl:value-of select="//tei:publicationStmt/tei:pubPlace"/> (<xsl:value-of select="//tei:publicationStmt/tei:date"/>)</p>
                            <p><strong>Serie:</strong> <xsl:value-of select="//tei:seriesStmt/tei:title"/></p>
                        </div>

                        <div class="modal-section">
                            <h3>2. Fonte Primaria</h3>
                            <p><strong>Rivista:</strong> <xsl:value-of select="//tei:sourceDesc//tei:monogr/tei:title[@type='main']"/></p>
                            <p><strong>Fondata da:</strong> <xsl:value-of select="//tei:sourceDesc//tei:monogr/tei:respStmt/tei:persName[1]/tei:surname"/> e <xsl:value-of select="//tei:sourceDesc//tei:monogr/tei:respStmt/tei:persName[2]/tei:surname"/></p>
                            <p><strong>Editore Originale:</strong> <xsl:value-of select="//tei:sourceDesc//tei:monogr/tei:imprint/tei:publisher"/> (<xsl:value-of select="//tei:sourceDesc//tei:monogr/tei:imprint/tei:pubPlace"/>)</p>
                            <p><strong>Consultazione:</strong> <a href="https://rassegnasettimanale.animi.it/" target="_blank">Archivio Elettronico La Rassegna</a></p>
                        </div>

                        <div class="modal-section">
                            <h3>3. Descrizione Codifica</h3>
                            <p><strong>Strumenti usati:</strong></p>
                            <ul>
                                <xsl:for-each select="//tei:encodingDesc/tei:appInfo/tei:application">
                                    <li><xsl:value-of select="tei:label"/> (v. <xsl:value-of select="@version"/>)</li>
                                </xsl:for-each>
                            </ul>
                        </div>

                        <div class="modal-section">
                            <h3>4. Parole Chiave (Temi)</h3>
                            <div class="keywords-tag-cloud">
                                <xsl:for-each select="//tei:profileDesc/tei:textClass/tei:keywords/tei:term">
                                    <span class="tag"><xsl:value-of select="."/></span>
                                </xsl:for-each>
                            </div>
                        </div>
                    </div>
                </div>
               
                <script src="script.js"></script> 
            </body>
        </html>
    </xsl:template>

    <xsl:template match="tei:div[@type='article']">
        <div class="article"><xsl:apply-templates/></div>
    </xsl:template>

    <xsl:template match="tei:head">
        <h3 class="article-title">
            <xsl:if test="@facs">
                <xsl:attribute name="data-facs"><xsl:value-of select="@facs"/></xsl:attribute>
                <xsl:attribute name="class">article-title clickable-text</xsl:attribute>
            </xsl:if>
            <xsl:apply-templates/>
        </h3>
    </xsl:template>

    <xsl:template match="tei:p">
        <p>
            <xsl:if test="@facs">
                <xsl:attribute name="data-facs"><xsl:value-of select="@facs"/></xsl:attribute>
                <xsl:attribute name="class">clickable-text</xsl:attribute>
            </xsl:if>
            <xsl:apply-templates/>
        </p>
    </xsl:template>

    <xsl:template match="tei:lb">
        <br/><span class="line-number"><xsl:value-of select="@n"/></span>
    </xsl:template>

    <xsl:template match="tei:pb">
        <div class="page-break">Inizio Pagina <xsl:value-of select="@n"/></div>
    </xsl:template>

    <xsl:template match="tei:persName">
        <a class="person link-to-list">
            <xsl:attribute name="href"><xsl:value-of select="@ref"/></xsl:attribute>
            <xsl:apply-templates/>
        </a>
    </xsl:template>

    <xsl:template match="tei:placeName | tei:geogName">
        <a class="place link-to-list">
            <xsl:attribute name="href"><xsl:value-of select="@ref"/></xsl:attribute>
            <xsl:apply-templates/>
        </a>
    </xsl:template>

    <xsl:template match="tei:orgName">
        <a class="org link-to-list">
            <xsl:attribute name="href"><xsl:value-of select="@ref"/></xsl:attribute>
            <xsl:apply-templates/>
        </a>
    </xsl:template>

    <xsl:template match="tei:title | tei:bibl">
        <xsl:choose>
            <xsl:when test="@ref">
                <a class="bibl link-to-list">
                    <xsl:attribute name="href"><xsl:value-of select="@ref"/></xsl:attribute>
                    <xsl:apply-templates/>
                </a>
            </xsl:when>
            <xsl:otherwise>
                <span class="bibl-static" style="font-style:italic;">
                    <xsl:apply-templates/>
                </span>
            </xsl:otherwise>
        </xsl:choose>
    </xsl:template>

    <xsl:template match="tei:date">
        <span class="date"><xsl:apply-templates/></span>
    </xsl:template>

    <xsl:template match="tei:eventName | tei:name[@type='event']">
        <a class="event link-to-list">
            <xsl:attribute name="href"><xsl:value-of select="@ref"/></xsl:attribute>
            <xsl:apply-templates/>
        </a>
    </xsl:template>

    <xsl:template match="tei:term">
        <span class="term"><xsl:apply-templates/></span>
    </xsl:template>

    <xsl:template match="tei:seg[@ana]">
        <span class="theme">
            <xsl:attribute name="class">theme clickable-text</xsl:attribute>
            <xsl:if test="@facs">
                <xsl:attribute name="data-facs"><xsl:value-of select="@facs"/></xsl:attribute>
            </xsl:if>
            <xsl:attribute name="title">
                <xsl:value-of select="key('temi', substring-after(@ana, '#'))"/>
            </xsl:attribute>
            <xsl:apply-templates/>
        </span>
    </xsl:template>

    <xsl:template match="tei:lg">
        <div class="poetry-stanza">
            <xsl:apply-templates/>
        </div>
    </xsl:template>

    <xsl:template match="tei:l">
        <div class="poetry-line">
            <span class="line-number"><xsl:value-of select="@n"/></span>
            <xsl:apply-templates/>
        </div>
    </xsl:template>

    <xsl:template match="tei:list">
        <ul class="text-list">
            <xsl:apply-templates/>
        </ul>
    </xsl:template>

    <xsl:template match="tei:item">
        <li>
            <xsl:if test="@facs">
                <xsl:attribute name="data-facs"><xsl:value-of select="@facs"/></xsl:attribute>
                <xsl:attribute name="class">clickable-text</xsl:attribute>
            </xsl:if>
            <xsl:apply-templates/>
        </li>
    </xsl:template>

    <xsl:template match="tei:listPerson | tei:listPlace | tei:listOrg | tei:listBibl | tei:listEvent">
        <div class="list-block">
            <h4 class="list-title"><xsl:value-of select="tei:head"/></h4>
            <div class="card-grid">
                <xsl:apply-templates select="tei:person | tei:place | tei:org | tei:bibl | tei:biblStruct | tei:event" mode="cards"/>
            </div>
        </div>
    </xsl:template>

    <xsl:template match="tei:person" mode="cards">
        <div class="info-card">
            <xsl:attribute name="id"><xsl:value-of select="@xml:id"/></xsl:attribute>
            <xsl:attribute name="onclick">goToText('<xsl:value-of select="@xml:id"/>')</xsl:attribute>
            
            <div class="card-header">
                <strong><xsl:value-of select="tei:persName"/></strong>
            </div>
            <div class="card-body">
                <xsl:if test="tei:occupation">
                    <p class="card-subtitle">Lavoro: <xsl:value-of select="tei:occupation"/></p>
                </xsl:if>
                <xsl:if test="tei:birth">
                    <p class="card-meta">Nascita: <xsl:value-of select="tei:birth/tei:date"/> (<xsl:value-of select="tei:birth/tei:placeName"/>)</p>
                </xsl:if>
                <xsl:if test="tei:death">
                    <p class="card-meta">Morte: <xsl:value-of select="tei:death/tei:date"/> (<xsl:value-of select="tei:death/tei:placeName"/>)</p>
                </xsl:if>
                <xsl:if test="tei:note">
                    <p class="card-desc"><xsl:value-of select="tei:note"/></p>
                </xsl:if>
            </div>
        </div>
    </xsl:template>

    <xsl:template match="tei:place" mode="cards">
        <div class="info-card">
            <xsl:attribute name="id"><xsl:value-of select="@xml:id"/></xsl:attribute>
            <xsl:attribute name="onclick">goToText('<xsl:value-of select="@xml:id"/>')</xsl:attribute>
            
            <div class="card-header">
                <strong><xsl:value-of select="tei:placeName"/></strong>
            </div>
            <div class="card-body">
                <xsl:if test="tei:location/tei:region or tei:location/tei:country">
                    <p class="card-meta">
                        <xsl:value-of select="tei:location/tei:region"/>
                        <xsl:if test="tei:location/tei:country"> (<xsl:value-of select="tei:location/tei:country"/>)</xsl:if>
                    </p>
                </xsl:if>
                <xsl:if test="tei:desc">
                    <p class="card-desc"><xsl:value-of select="tei:desc"/></p>
                </xsl:if>
            </div>
        </div>
    </xsl:template>

    <xsl:template match="tei:bibl | tei:biblStruct" mode="cards">
        <div class="info-card">
            <xsl:attribute name="id"><xsl:value-of select="@xml:id"/></xsl:attribute>
            <xsl:attribute name="onclick">goToText('<xsl:value-of select="@xml:id"/>')</xsl:attribute>
            
            <div class="card-header">
                <strong>
                    <xsl:choose>
                        <xsl:when test="tei:monogr/tei:title">
                            <xsl:value-of select="tei:monogr/tei:title"/>
                        </xsl:when>
                        <xsl:otherwise>
                            <xsl:value-of select="tei:title"/>
                        </xsl:otherwise>
                    </xsl:choose>
                </strong>
            </div>
            <div class="card-body">
                <xsl:if test=".//tei:author/tei:persName">
                    <p class="card-subtitle">
                        <span style="color:#2c3e50; font-weight:bold;">Autore: </span> 
                        <xsl:value-of select=".//tei:author/tei:persName"/>
                    </p>
                </xsl:if>
                <xsl:if test=".//tei:editor/tei:persName">
                    <p class="card-subtitle">
                        <span style="color:#2c3e50; font-weight:bold;">Curatore: </span> 
                        <xsl:value-of select=".//tei:editor/tei:persName"/>
                    </p>
                </xsl:if>
                <xsl:if test=".//tei:imprint">
                    <p class="card-meta">
                        <xsl:if test=".//tei:pubPlace">
                            <xsl:value-of select=".//tei:pubPlace"/>
                        </xsl:if>
                        <xsl:if test=".//tei:publisher">
                            <xsl:if test=".//tei:pubPlace">, </xsl:if> <xsl:value-of select=".//tei:publisher"/>
                        </xsl:if>
                    </p>
                </xsl:if>
                <xsl:if test=".//tei:date">
                    <p class="card-meta">Anno: <xsl:value-of select=".//tei:date"/></p>
                </xsl:if>
                <xsl:if test=".//tei:biblScope">
                    <p class="card-meta">Pagine: <xsl:value-of select=".//tei:biblScope"/></p>
                </xsl:if>
                <xsl:if test="tei:note">
                    <p class="card-desc"><xsl:value-of select="tei:note"/></p>
                </xsl:if>
            </div>
        </div>
    </xsl:template>

    <xsl:template match="tei:event" mode="cards">
        <div class="info-card">
            <xsl:attribute name="id"><xsl:value-of select="@xml:id"/></xsl:attribute>
            <xsl:attribute name="onclick">goToText('<xsl:value-of select="@xml:id"/>')</xsl:attribute>
            
            <div class="card-header">
                <strong><xsl:value-of select="tei:label"/></strong>
            </div>
            <div class="card-body">
                <div class="date-badge">
                    <xsl:choose>
                        <xsl:when test="@from and @to">
                            Dal <xsl:value-of select="@from"/> al <xsl:value-of select="@to"/>
                        </xsl:when>
                        <xsl:when test="@when">
                            Data: <xsl:value-of select="@when"/>
                        </xsl:when>
                    </xsl:choose>
                </div>
                <xsl:if test="tei:desc">
                    <p class="card-desc"><xsl:value-of select="tei:desc"/></p>
                </xsl:if>
            </div>
        </div>
    </xsl:template>

   <xsl:template match="tei:org" mode="cards">
         <div class="info-card">
            <xsl:attribute name="id"><xsl:value-of select="@xml:id"/></xsl:attribute>
            <xsl:attribute name="onclick">goToText('<xsl:value-of select="@xml:id"/>')</xsl:attribute>
            <div class="card-header">
                <strong><xsl:value-of select="tei:orgName"/></strong>
            </div>
            <div class="card-body">
                <xsl:if test="tei:desc">
                    <p class="card-desc">
                        <xsl:choose>
                            <xsl:when test="tei:desc/tei:ref">
                                <a target="_blank" style="color:blue; text-decoration:underline;">
                                    <xsl:attribute name="href"><xsl:value-of select="tei:desc/tei:ref/@target"/></xsl:attribute>
                                    <xsl:value-of select="tei:desc/tei:ref"/>
                                </a>
                            </xsl:when>
                            <xsl:otherwise>
                                <xsl:value-of select="tei:desc"/>
                            </xsl:otherwise>
                        </xsl:choose>
                    </p>
                </xsl:if>
            </div>
        </div>
    </xsl:template>

</xsl:stylesheet>