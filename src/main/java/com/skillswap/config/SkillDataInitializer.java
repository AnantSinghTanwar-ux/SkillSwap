package com.skillswap.config;

import java.util.List;

import jakarta.annotation.PostConstruct;

import org.springframework.stereotype.Component;
import org.springframework.transaction.annotation.Transactional;

import com.skillswap.model.Skill;
import com.skillswap.service.SkillService;

/**
 * Seeds a baseline set of skills so the profile dropdowns always have
 * something to show, even on a fresh database.
 */
@Component
public class SkillDataInitializer {

    private final SkillService skillService;

    public SkillDataInitializer(SkillService skillService) {
        this.skillService = skillService;
    }

    @PostConstruct
    @Transactional
    public void seedSkills() {
        List<Skill> existing = skillService.findAll();
        if (!existing.isEmpty()) {
            return;
        }

        String[] defaults = {
                "Java", "Python", "JavaScript", "C#", "SQL",
                "HTML", "CSS", "React", "Angular", "Spring"
        };

        for (String name : defaults) {
            Skill skill = new Skill();
            skill.setSkillName(name);
            skillService.save(skill);
        }
    }
}
