/* FUNZIONI PER I PULSANTI (Logica ON/OFF corretta) */
function highlight(className, color, btn) {
    const elements = document.querySelectorAll('.' + className);
    if (elements.length === 0) return;

    // Controlliamo se il bottone cliccato ha già la classe 'active'
    const isActive = btn.classList.contains('active');

    if (isActive) {
        // SPEGNI
        btn.classList.remove('active');
        elements.forEach(el => {
            el.style.backgroundColor = ''; 
            el.style.boxShadow = '';
            el.style.color = ''; 
        });
    } else {
        // ACCENDI
        btn.classList.add('active');
        elements.forEach(el => {
            el.style.backgroundColor = color;
            el.style.boxShadow = '0 0 4px ' + color;
            el.style.color = '#000'; 
        });
    }
}

function resetHighlights() {
    // Spegni testo
    const allText = document.querySelectorAll('.person, .place, .org, .bibl, .date, .event, .theme');
    allText.forEach(el => {
        el.style.backgroundColor = '';
        el.style.boxShadow = '';
        el.style.color = '';
    });
    // Spegni bottoni
    const allButtons = document.querySelectorAll('.button-group button');
    allButtons.forEach(btn => btn.classList.remove('active'));
    
    // Rimuovi evidenziazioni delle zone immagine
    const allZones = document.querySelectorAll('.active-zone');
    allZones.forEach(zone => zone.classList.remove('active-zone'));
}

/* NAVIGAZIONE BACK -> TEXT (Corretta) */
function goToText(id) {
    if (!id) return;

    // Cerca il link nel testo che ha href uguale a "#ID"
    let targetRef = "#" + id;
    let occurrences = document.querySelectorAll('a[href="' + targetRef + '"]');

    if (occurrences.length > 0) {
        let firstOccurrence = occurrences[0];
        
        // Scroll fluido al link
        firstOccurrence.scrollIntoView({behavior: "smooth", block: "center"});
        
        // Effetto visivo (pulsazione o colore giallo momentaneo)
        firstOccurrence.classList.add('highlight-pulse'); 
        
        // Rimuove l'effetto dopo 2 secondi
        setTimeout(() => {
            firstOccurrence.classList.remove('highlight-pulse');
        }, 2000);

    } else {
        alert("Nessun riferimento trovato nel testo per questa voce.");
    }
}

/* GESTIONE COLLEGAMENTO TESTO -> FACSIMILE */
document.addEventListener('DOMContentLoaded', function() {
    const clickableElements = document.querySelectorAll('.clickable-text');
    const facsimileContainer = document.getElementById('facsimile-column'); // Il contenitore che deve scrollare

    clickableElements.forEach(element => {
        element.addEventListener('mouseover', function() {
            let facsId = this.getAttribute('data-facs');
            if (facsId && facsId.startsWith('#')) facsId = facsId.substring(1);
            
            const zone = document.getElementById(facsId);
            
            if (zone) {
                // (Rettangolo Rosso)
                zone.classList.add('active-zone');

                // Calcola la posizione della zona relativa al contenitore delle immagini
                const containerRect = facsimileContainer.getBoundingClientRect();
                const zoneRect = zone.getBoundingClientRect();
                
                // Calcola di quanto dobbiamo scrollare per centrare la zona
                const offset = zoneRect.top - containerRect.top - (facsimileContainer.clientHeight / 2) + (zoneRect.height / 2);

                // Eseguiamo lo scroll sul contenitore
                facsimileContainer.scrollBy({
                    top: offset,
                    behavior: 'smooth'
                });
            }
        });

        element.addEventListener('mouseout', function() {
            let facsId = this.getAttribute('data-facs');
            if (facsId && facsId.startsWith('#')) facsId = facsId.substring(1);
            
            const zone = document.getElementById(facsId);
            if (zone) zone.classList.remove('active-zone');
        });
    });
});

/* SCROLL */
function scrollToTop() {
    const textCol = document.getElementById('text-column');
    if(textCol) textCol.scrollTo({ top: 0, behavior: 'smooth' });
    const facsCol = document.getElementById('facsimile-column');
    if(facsCol) facsCol.scrollTo({ top: 0, behavior: 'smooth' });
}

function scrollToBottom() {
    const textCol = document.getElementById('text-column');
    if(textCol) textCol.scrollTo({ top: textCol.scrollHeight, behavior: 'smooth' });
}

/* FUNZIONI MODALE */
function openModal() {
    document.getElementById('infoModal').style.display = 'block';
}

function closeModal() {
    document.getElementById('infoModal').style.display = 'none';
}

window.onclick = function(event) {
    const modal = document.getElementById('infoModal');
    if (event.target == modal) {
        modal.style.display = 'none';
    }
}